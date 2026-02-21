import { ApiProperty } from '@nestjs/swagger';
import { IsString, IsNumber, IsInt, Min } from 'class-validator';
import { Type } from 'class-transformer';

export class CreateProductDto {
  @ApiProperty({ example: 'Laptop HP' })
  @IsString()
  nombre: string;

  @ApiProperty({ example: 'Laptop de alto rendimiento' })
  @IsString()
  descripcion: string;

  @ApiProperty({ example: 999.99 })
  @IsNumber()
  @Min(0.01, { message: 'El precio debe ser mayor a 0' })
  @Type(() => Number)
  precio: number;

  @ApiProperty({ example: 10 })
  @IsInt()
  @Min(0, { message: 'El stock no puede ser negativo' })
  @Type(() => Number)
  stock: number;

  @ApiProperty({ example: 1 })
  @IsInt()
  @Type(() => Number)
  categoriaId: number;
}
