import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Product } from './entities/product.entity';
import { Category } from '../categories/entities/category.entity';
import { User } from '../users/entities/user.entity';
import { ProductsService } from './products.service';
import { ProductsController } from './products.controller';
import { ProductOwnershipGuard } from './guards/product-ownership.guard';
import { AuthModule } from '../auth/auth.module';

@Module({
  imports: [
    TypeOrmModule.forFeature([Product, Category, User]),
    AuthModule,
  ],
  controllers: [ProductsController],
  providers: [ProductsService, ProductOwnershipGuard],
  exports: [ProductsService],
})
export class ProductsModule {}
