import {
  Injectable,
  NotFoundException,
  ConflictException,
  BadRequestException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Category } from './entities/category.entity';
import { CreateCategoryDto } from './dto/create-category.dto';
import { UpdateCategoryDto } from './dto/update-category.dto';

@Injectable()
export class CategoriesService {
  constructor(
    @InjectRepository(Category)
    private readonly categoryRepository: Repository<Category>,
  ) {}

  async findAll() {
    const categories = await this.categoryRepository.find({
      relations: ['products'],
      order: { nombre: 'ASC' },
    });

    return categories.map(({ products, ...category }) => ({
      ...category,
      productCount: products?.length ?? 0,
    }));
  }

  async findOne(id: number) {
    const category = await this.categoryRepository.findOne({
      where: { id },
      relations: ['products'],
    });

    if (!category) {
      throw new NotFoundException(`Categoría con id ${id} no encontrada`);
    }

    const { products, ...rest } = category;
    return {
      ...rest,
      productCount: products?.length ?? 0,
    };
  }

  async create(createCategoryDto: CreateCategoryDto) {
    await this.validateUniqueName(createCategoryDto.nombre);

    const category = this.categoryRepository.create(createCategoryDto);
    return this.categoryRepository.save(category);
  }

  async update(id: number, updateCategoryDto: UpdateCategoryDto) {
    const category = await this.categoryRepository.findOne({
      where: { id },
    });

    if (!category) {
      throw new NotFoundException(`Categoría con id ${id} no encontrada`);
    }

    if (updateCategoryDto.nombre && updateCategoryDto.nombre !== category.nombre) {
      await this.validateUniqueName(updateCategoryDto.nombre);
    }

    Object.assign(category, updateCategoryDto);
    return this.categoryRepository.save(category);
  }

  async remove(id: number) {
    const category = await this.categoryRepository.findOne({
      where: { id },
      relations: ['products'],
    });

    if (!category) {
      throw new NotFoundException(`Categoría con id ${id} no encontrada`);
    }

    if (category.products && category.products.length > 0) {
      throw new BadRequestException(
        'No se puede eliminar la categoría porque tiene productos asociados',
      );
    }

    await this.categoryRepository.remove(category);
    return { message: 'Categoría eliminada correctamente' };
  }

  private async validateUniqueName(nombre: string) {
    const existing = await this.categoryRepository.findOne({
      where: { nombre },
    });

    if (existing) {
      throw new ConflictException(`Ya existe una categoría con el nombre "${nombre}"`);
    }
  }
}
