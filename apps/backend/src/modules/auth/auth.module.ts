import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { CompanyEmployeesModule } from '../company-employees/company-employees.module';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';
import { DeviceBindingService } from './device-binding.service';
import { LoginThrottleService } from './login-throttle.service';
import { SessionService } from './session.service';
import { TokenService } from './token.service';

@Module({
  imports: [JwtModule.register({}), CompanyEmployeesModule],
  controllers: [AuthController],
  providers: [
    AuthService,
    SessionService,
    TokenService,
    DeviceBindingService,
    LoginThrottleService,
  ],
  exports: [SessionService, DeviceBindingService],
})
export class AuthModule {}
