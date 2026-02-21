import { ApiProperty } from '@nestjs/swagger';
import { IsInt, Min } from 'class-validator';
import { Type } from 'class-transformer';

export class UpdateStockDto {
  @ApiProperty({ example: 15, description: 'Stock debe ser entero >= 0' })
  @IsInt()
  @Min(0, { message: 'El stock no puede ser negativo' })
  @Type(() => Number)
  stock: number;
}
