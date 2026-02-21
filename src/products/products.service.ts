import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
  OnModuleInit,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { IsNull, Repository } from 'typeorm';
import { Product } from './entities/product.entity';
import { Category } from '../categories/entities/category.entity';
import { User, UserRole } from '../users/entities/user.entity';
import { CreateProductDto } from './dto/create-product.dto';
import { UpdateProductDto } from './dto/update-product.dto';
import { QueryProductDto } from './dto/query-product.dto';
import { UpdateStockDto } from './dto/update-stock.dto';

@Injectable()
export class ProductsService implements OnModuleInit {
  constructor(
    @InjectRepository(Product)
    private readonly productRepository: Repository<Product>,
    @InjectRepository(Category)
    private readonly categoryRepository: Repository<Category>,
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
  ) {}

  async onModuleInit() {
    await this.assignOrphanProductsToAdmin();
  }

  private async assignOrphanProductsToAdmin() {
    let assignTo = await this.userRepository.findOne({
      where: { rol: UserRole.ADMIN },
    });
    if (!assignTo) {
      assignTo = await this.userRepository.findOne({
        order: { id: 'ASC' },
      });
      if (assignTo) {
        assignTo.rol = UserRole.ADMIN;
        await this.userRepository.save(assignTo);
      }
    }

    const orphanProducts = await this.productRepository.find({
      where: { creadorId: IsNull() },
    });
    if (orphanProducts.length === 0 || !assignTo) return;

    for (const product of orphanProducts) {
      product.creadorId = assignTo.id;
      await this.productRepository.save(product);
    }
  }

  async findAll(query: QueryProductDto) {
    const { page = 1, limit = 10, categoryId, search } = query;
    const skip = (page - 1) * limit;

    const queryBuilder = this.productRepository
      .createQueryBuilder('product')
      .leftJoinAndSelect('product.category', 'category')
      .orderBy('product.id', 'ASC');

    if (categoryId) {
      queryBuilder.andWhere('product.categoria_id = :categoryId', {
        categoryId,
      });
    }

    if (search) {
      queryBuilder.andWhere(
        '(product.nombre ILIKE :search OR product.descripcion ILIKE :search)',
        { search: `%${search}%` },
      );
    }

    const [products, total] = await queryBuilder
      .skip(skip)
      .take(limit)
      .getManyAndCount();

    return {
      data: products,
      meta: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async findOne(id: number) {
    const product = await this.productRepository.findOne({
      where: { id },
      relations: ['category', 'creador'],
    });

    if (!product) {
      throw new NotFoundException(`Producto con id ${id} no encontrado`);
    }

    return product;
  }

  async create(createProductDto: CreateProductDto, userId: number) {
    await this.validateCategoryExists(createProductDto.categoriaId);

    const product = this.productRepository.create({
      ...createProductDto,
      creadorId: userId,
    });
    return this.productRepository.save(product);
  }

  async findLowStock(threshold: number = 10) {
    return this.productRepository
      .createQueryBuilder('product')
      .leftJoinAndSelect('product.category', 'category')
      .leftJoinAndSelect('product.creador', 'creador')
      .where('product.stock < :threshold', { threshold })
      .orderBy('product.stock', 'ASC')
      .getMany();
  }

  async findMyProducts(userId: number, query: QueryProductDto) {
    const { page = 1, limit = 10 } = query;
    const skip = (page - 1) * limit;

    const [products, total] = await this.productRepository.findAndCount({
      where: { creadorId: userId },
      relations: ['category'],
      order: { id: 'ASC' },
      skip,
      take: limit,
    });

    return {
      data: products,
      meta: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async updateStock(
    id: number,
    updateStockDto: UpdateStockDto,
    userId: number,
    userRol: UserRole,
  ) {
    const product = await this.productRepository.findOne({
      where: { id },
      relations: ['category'],
    });

    if (!product) {
      throw new NotFoundException(`Producto con id ${id} no encontrado`);
    }

    if (userRol !== UserRole.ADMIN && product.creadorId !== userId) {
      throw new ForbiddenException(
        'No tienes permisos para modificar el stock de este producto',
      );
    }

    product.stock = updateStockDto.stock;
    return this.productRepository.save(product);
  }

  async update(
    id: number,
    updateProductDto: UpdateProductDto,
    userId: number,
    userRol: UserRole,
  ) {
    const product = await this.productRepository.findOne({
      where: { id },
      relations: ['category'],
    });

    if (!product) {
      throw new NotFoundException(`Producto con id ${id} no encontrado`);
    }

    if (userRol !== UserRole.ADMIN && product.creadorId !== userId) {
      throw new ForbiddenException(
        'No tienes permisos para modificar este producto',
      );
    }

    if (updateProductDto.categoriaId) {
      await this.validateCategoryExists(updateProductDto.categoriaId);
    }

    if (updateProductDto.precio !== undefined && updateProductDto.precio <= 0) {
      throw new BadRequestException('El precio debe ser mayor a 0');
    }

    if (updateProductDto.stock !== undefined && updateProductDto.stock < 0) {
      throw new BadRequestException('El stock no puede ser negativo');
    }

    Object.assign(product, updateProductDto);
    return this.productRepository.save(product);
  }

  async remove(id: number, userId: number, userRol: UserRole) {
    const product = await this.productRepository.findOne({
      where: { id },
    });

    if (!product) {
      throw new NotFoundException(`Producto con id ${id} no encontrado`);
    }

    if (userRol !== UserRole.ADMIN && product.creadorId !== userId) {
      throw new ForbiddenException(
        'No tienes permisos para eliminar este producto',
      );
    }

    await this.productRepository.remove(product);
    return { message: 'Producto eliminado correctamente' };
  }

  private async validateCategoryExists(categoryId: number) {
    const category = await this.categoryRepository.findOne({
      where: { id: categoryId },
    });

    if (!category) {
      throw new BadRequestException(
        `La categoría con id ${categoryId} no existe`,
      );
    }
  }
}
