import { Controller, Get, Post, UseGuards } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { LightControlService } from '../application/light-control.service';

@Controller('light-control')
@UseGuards(AuthGuard('jwt'))

export class LightControlController {
  constructor(private readonly lightControlService: LightControlService) {}
  // Endpoint BFF Mobile (ringkas)
  @Get('mobile')
  getMobileStatus() {
    return this.lightControlService.getMobileStatus();
  }
  // Endpoint BFF Web (detail)
  @Get('web')
  getWebStatus() {
    return this.lightControlService.getWebStatus();
  }
  // Endpoint aksi ubah status saklar lampu
  @Post('toggle')
  toggleLight() {
    return this.lightControlService.toggleLight();
  }
}
