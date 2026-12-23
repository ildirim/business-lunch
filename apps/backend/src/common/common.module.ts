import { Global, Module } from '@nestjs/common';
import { BusinessClock } from './business-clock';
import { PasswordService } from './security/password.service';

@Global()
@Module({
  providers: [BusinessClock, PasswordService],
  exports: [BusinessClock, PasswordService],
})
export class CommonModule {}
