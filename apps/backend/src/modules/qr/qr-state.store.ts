import { Injectable } from '@nestjs/common';
import { RedisService } from '../../infrastructure/redis/redis.service.js';

export type QrLiveStatus = 'ISSUED' | 'SCANNED' | 'REDEEMING' | 'REDEEMED' | 'REVOKED' | 'FAILED';

/** Live token state kept in Redis. Timestamps are epoch milliseconds stored as strings. */
export interface QrState {
  id: string;
  userId: string;
  subscriptionId: string;
  branchId: string;
  menuId: string;
  userDeviceId: string;
  nonceHash: string;
  issuedAt: string;
  expiresAt: string;
  status: QrLiveStatus;
  verificationId?: string;
  staffId?: string;
  scannedAt?: string;
  verificationExpiresAt?: string;
  redemptionId?: string;
}

const tokenKey = (id: string) => `qr:token:${id}`;
const verificationKey = (id: string) => `qr:verification:${id}`;
const userPointerKey = (userId: string) => `qr:user:${userId}`;

/** ISSUED → SCANNED, atomically, only if the nonce matches and the token has not expired. */
const SCAN_SCRIPT = `
local raw = redis.call('GET', KEYS[1])
if not raw then return {'NOT_FOUND'} end
local s = cjson.decode(raw)
if s.nonceHash ~= ARGV[2] then return {'INVALID'} end
if s.status == 'REDEEMED' or s.status == 'REDEEMING' then return {'ALREADY_REDEEMED'} end
if s.status == 'SCANNED' then return {'ALREADY_SCANNED'} end
if s.status ~= 'ISSUED' then return {s.status} end
if tonumber(ARGV[1]) > tonumber(s.expiresAt) then return {'EXPIRED'} end
s.status = 'SCANNED'
s.verificationId = ARGV[4]
s.staffId = ARGV[3]
s.scannedAt = ARGV[1]
s.verificationExpiresAt = tostring(tonumber(ARGV[1]) + tonumber(ARGV[5]))
redis.call('SET', KEYS[1], cjson.encode(s), 'KEEPTTL')
redis.call('SET', KEYS[2], s.id, 'PX', ARGV[5])
return {'OK'}
`;

/** SCANNED → REDEEMING for the staff member who scanned, inside the verification window. */
const CONFIRM_SCRIPT = `
local raw = redis.call('GET', KEYS[1])
if not raw then return {'NOT_FOUND'} end
local s = cjson.decode(raw)
if s.status == 'REDEEMED' and s.verificationId == ARGV[2] and s.staffId == ARGV[3] then return {'REPLAY', raw} end
if s.status == 'REDEEMING' and s.verificationId == ARGV[2] and s.staffId == ARGV[3] then return {'IN_PROGRESS', raw} end
if s.status == 'REDEEMED' or s.status == 'REDEEMING' then return {'ALREADY_REDEEMED', raw} end
if s.status == 'FAILED' or s.status == 'REVOKED' then return {s.status, raw} end
if s.status ~= 'SCANNED' or s.verificationId ~= ARGV[2] or s.staffId ~= ARGV[3] then return {'INVALID_VERIFICATION', raw} end
if tonumber(ARGV[1]) > tonumber(s.verificationExpiresAt) then return {'VERIFICATION_EXPIRED', raw} end
s.status = 'REDEEMING'
redis.call('SET', KEYS[1], cjson.encode(s), 'KEEPTTL')
return {'OK', raw}
`;

/** Moves a token from one of `ARGV[1]` (comma-separated) to `ARGV[2]`, optionally recording a redemption id. */
const TRANSITION_SCRIPT = `
local raw = redis.call('GET', KEYS[1])
if not raw then return 0 end
local s = cjson.decode(raw)
local allowed = false
for status in string.gmatch(ARGV[1], '[^,]+') do
  if s.status == status then allowed = true end
end
if not allowed then return 0 end
s.status = ARGV[2]
if ARGV[3] ~= '' then s.redemptionId = ARGV[3] end
redis.call('SET', KEYS[1], cjson.encode(s), 'KEEPTTL')
return 1
`;

export type ScanResult = 'OK' | 'NOT_FOUND' | 'INVALID' | 'ALREADY_REDEEMED' | 'ALREADY_SCANNED' | 'EXPIRED' | 'REVOKED' | 'FAILED';
export type ConfirmResult = 'OK' | 'NOT_FOUND' | 'REPLAY' | 'IN_PROGRESS' | 'ALREADY_REDEEMED' | 'FAILED' | 'REVOKED' | 'INVALID_VERIFICATION' | 'VERIFICATION_EXPIRED';

@Injectable()
export class QrStateStore {
  constructor(private readonly redis: RedisService) {}

  async save(state: QrState, ttlMs: number): Promise<void> {
    await this.redis.client
      .multi()
      .set(tokenKey(state.id), JSON.stringify(state), 'PX', ttlMs)
      .set(userPointerKey(state.userId), state.id, 'PX', ttlMs)
      .exec();
  }

  async get(id: string): Promise<QrState | null> {
    const raw = await this.redis.client.get(tokenKey(id));
    return raw ? (JSON.parse(raw) as QrState) : null;
  }

  async activeTokenOf(userId: string): Promise<string | null> {
    return this.redis.client.get(userPointerKey(userId));
  }

  async tokenForVerification(verificationId: string): Promise<string | null> {
    return this.redis.client.get(verificationKey(verificationId));
  }

  async scan(id: string, nonceHash: string, staffId: string, verificationId: string, nowMs: number, verificationTtlMs: number): Promise<ScanResult> {
    const [result] = (await this.redis.client.eval(
      SCAN_SCRIPT,
      2,
      tokenKey(id),
      verificationKey(verificationId),
      String(nowMs),
      nonceHash,
      staffId,
      verificationId,
      String(verificationTtlMs),
    )) as [ScanResult];
    return result;
  }

  async confirm(id: string, verificationId: string, staffId: string, nowMs: number): Promise<{ result: ConfirmResult; state?: QrState }> {
    const [result, raw] = (await this.redis.client.eval(CONFIRM_SCRIPT, 1, tokenKey(id), String(nowMs), verificationId, staffId)) as [ConfirmResult, string?];
    return { result, state: raw ? (JSON.parse(raw) as QrState) : undefined };
  }

  /** Keeps the verification → token mapping after a redemption so a retried confirmation can be replayed. */
  async retainVerification(verificationId: string, tokenId: string, ttlMs: number): Promise<void> {
    await this.redis.client.set(verificationKey(verificationId), tokenId, 'PX', ttlMs);
  }

  async transition(id: string, from: QrLiveStatus[], to: QrLiveStatus, redemptionId = ''): Promise<boolean> {
    const changed = (await this.redis.client.eval(TRANSITION_SCRIPT, 1, tokenKey(id), from.join(','), to, redemptionId)) as number;
    return changed === 1;
  }
}
