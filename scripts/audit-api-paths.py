#!/usr/bin/env python3
"""Checks that every endpoint the clients call exists in the backend's OpenAPI document.

Usage: python3 scripts/audit-api-paths.py [docs/api/openapi.json]
Exit code 1 when a client calls an endpoint the API does not have.
"""
import json, re, sys, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
spec = json.load(open(sys.argv[1] if len(sys.argv) > 1 else ROOT / 'docs/api/openapi.json'))
PREFIX = '/api/v1'

def norm(path: str) -> str:
    path = path.split('?')[0]
    path = re.sub(r'\$\{[^}]+\}', '{}', path)          # TS / Dart ${expr}
    path = re.sub(r'\$[A-Za-z_][A-Za-z0-9_]*', '{}', path)  # Dart $var
    path = re.sub(r'\{[^}]*\}', '{}', path)               # OpenAPI {id}
    return path.rstrip('/') or '/'

api = {}
for path, ops in spec['paths'].items():
    for method in ops:
        if method in ('get', 'post', 'put', 'patch', 'delete'):
            api.setdefault(norm(path.removeprefix(PREFIX)), set()).add(method.upper())

calls = []  # (client, file, method, path)
ts_call = re.compile(r"\b(?:api|http|client\.http)\s*\.(get|post|put|patch|delete)\s*(?:<.*?>)?\(\s*[`'\"]([^`'\"]+)[`'\"]")
for f in (ROOT / 'apps/admin/src').rglob('*.ts*'):
    if '.test.' in f.name:
        continue
    for m in ts_call.finditer(f.read_text()):
        calls.append(('admin', f.relative_to(ROOT), m.group(1).upper(), m.group(2)))
dart_call = re.compile(r"_api\.(get|post|put|patch|delete)(?:<[^>]*>)?\(\s*'([^']+)'")
for app in ('user-app', 'partner-app'):
    for f in (ROOT / 'apps' / app / 'lib').rglob('*.dart'):
        if f.name.endswith(('.g.dart', '.freezed.dart')):
            continue
        for m in dart_call.finditer(f.read_text()):
            calls.append((app, f.relative_to(ROOT), m.group(1).upper(), m.group(2)))
        # Raw refresh calls made outside the wrapper.
        for m in re.finditer(r"_refreshDio\.post<.*?>\(\s*'([^']+)'", f.read_text()):
            calls.append((app, f.relative_to(ROOT), 'POST', m.group(1)))

missing = [(c, f, m, p) for c, f, m, p in calls if m not in api.get(norm(p), set())]
by_client = {}
for c, *_ in calls:
    by_client[c] = by_client.get(c, 0) + 1
print('client calls checked:', ', '.join(f'{k}={v}' for k, v in sorted(by_client.items())))
used = {norm(p) for *_, p in calls}
unused = sorted(p for p in api if p not in used and not p.startswith('/health') and 'webhooks' not in p and p != '/qr/verify')
print(f'API operations not used by any client: {len(unused)}')
for p in unused:
    print('   ', ', '.join(sorted(api[p])), p)
if missing:
    print('MISMATCHES:')
    for c, f, m, p in missing:
        print(f'  {c}: {m} {p}  ({f})')
    sys.exit(1)
print('OK: every client call matches an API operation')
