import {
  Injectable,
  CanActivate,
  ExecutionContext,
  ForbiddenException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Product } from '../entities/product.entity';
import { UserRole } from '../../users/entities/user.entity';

@Injectable()
export class ProductOwnershipGuard implements CanActivate {
  constructor(
    @InjectRepository(Product)
    private readonly productRepository: Repository<Product>,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest();
    const user = request.user;
    const productId = parseInt(request.params.id, 10);

    if (!user) {
      throw new ForbiddenException('No autenticado');
    }

    if (user.rol === UserRole.ADMIN) {
      return true;
    }

    const product = await this.productRepository.findOne({
      where: { id: productId },
      select: ['id', 'creadorId'],
    });

    if (!product) {
      return true;
    }

    if (product.creadorId === null) {
      throw new ForbiddenException(
        'Solo un administrador puede modificar este producto',
      );
    }

    if (product.creadorId !== user.sub) {
      throw new ForbiddenException(
        'No tienes permisos para modificar este producto',
      );
    }

    return true;
  }
}
