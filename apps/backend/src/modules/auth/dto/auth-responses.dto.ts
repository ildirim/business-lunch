import { ApiProperty } from '@nestjs/swagger';

export class TokenPairDto {
  @ApiProperty() accessToken!: string;
  @ApiProperty({ description: 'Access token lifetime in seconds' })
  accessTokenExpiresIn!: number;
  @ApiProperty() refreshToken!: string;
  @ApiProperty({ format: 'date-time' }) refreshTokenExpiresAt!: string;
  @ApiProperty({ enum: ['Bearer'] }) tokenType!: 'Bearer';
}

export class AdminProfileDto {
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty() email!: string;
  @ApiProperty() fullName!: string;
  @ApiProperty({ type: [String] }) roles!: string[];
  @ApiProperty({ type: [String] }) permissions!: string[];
}

export class AdminLoginResponseDto {
  @ApiProperty({ type: TokenPairDto }) tokens!: TokenPairDto;
  @ApiProperty({ type: AdminProfileDto }) admin!: AdminProfileDto;
}
