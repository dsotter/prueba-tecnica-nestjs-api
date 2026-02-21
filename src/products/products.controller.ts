import {
  Controller,
  Get,
  Post,
  Put,
  Delete,
  Body,
  Param,
  Query,
  ParseIntPipe,
  UseGuards,
  DefaultValuePipe,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ProductsService } from './products.service';
import { CreateProductDto } from './dto/create-product.dto';
import { UpdateProductDto } from './dto/update-product.dto';
import { UpdateStockDto } from './dto/update-stock.dto';
import { QueryProductDto } from './dto/query-product.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { ProductOwnershipGuard } from './guards/product-ownership.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { CurrentUser } from '../auth/decorators/current-user.decorator';
import { UserRole } from '../users/entities/user.entity';

@ApiTags('Productos')
@Controller('products')
export class ProductsController {
  constructor(private readonly productsService: ProductsService) {}

  @Get()
  @ApiOperation({
    summary: 'Listar productos',
    description:
      'Soporta paginación (page, limit), filtro por categoryId y búsqueda por nombre/descripción',
  })
  findAll(@Query() query: QueryProductDto) {
    return this.productsService.findAll(query);
  }

  @Get('low-stock')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.ADMIN)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Productos con stock bajo (solo ADMIN)',
    description: 'Lista productos con stock menor al threshold (default: 10)',
  })
  findLowStock(
    @Query('threshold', new DefaultValuePipe(10), ParseIntPipe) threshold: number,
  ) {
    return this.productsService.findLowStock(threshold);
  }

  @Get('my-products')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Mis productos' })
  findMyProducts(
    @CurrentUser('sub') userId: number,
    @Query() query: QueryProductDto,
  ) {
    return this.productsService.findMyProducts(userId, query);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Obtener producto por ID' })
  findOne(@Param('id', ParseIntPipe) id: number) {
    return this.productsService.findOne(id);
  }

  @Post()
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Crear producto (requiere JWT)' })
  create(
    @Body() createProductDto: CreateProductDto,
    @CurrentUser('sub') userId: number,
  ) {
    return this.productsService.create(createProductDto, userId);
  }

  @Put(':id/stock')
  @UseGuards(JwtAuthGuard, ProductOwnershipGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Actualizar stock (creador o ADMIN)' })
  updateStock(
    @Param('id', ParseIntPipe) id: number,
    @Body() updateStockDto: UpdateStockDto,
    @CurrentUser('sub') userId: number,
    @CurrentUser('rol') userRol: UserRole,
  ) {
    return this.productsService.updateStock(
      id,
      updateStockDto,
      userId,
      userRol,
    );
  }

  @Put(':id')
  @UseGuards(JwtAuthGuard, ProductOwnershipGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Actualizar producto (creador o ADMIN)' })
  update(
    @Param('id', ParseIntPipe) id: number,
    @Body() updateProductDto: UpdateProductDto,
    @CurrentUser('sub') userId: number,
    @CurrentUser('rol') userRol: UserRole,
  ) {
    return this.productsService.update(id, updateProductDto, userId, userRol);
  }

  @Delete(':id')
  @UseGuards(JwtAuthGuard, ProductOwnershipGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Eliminar producto (creador o ADMIN)' })
  remove(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser('sub') userId: number,
    @CurrentUser('rol') userRol: UserRole,
  ) {
    return this.productsService.remove(id, userId, userRol);
  }
}
