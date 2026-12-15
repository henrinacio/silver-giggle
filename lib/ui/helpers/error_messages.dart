import 'package:vehicle_management/core/enums/business_error_code.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';

class ErrorMessages {
  const ErrorMessages._();

  static const String unexpected = 'Ocorreu um erro inesperado.';

  static String fromException(BusinessException exception) {
    return switch (exception.code) {
      BusinessErrorCode.brandNameRequired => 'O nome da marca é obrigatório.',
      BusinessErrorCode.brandNameDuplicate => 'Já existe uma marca com este nome.',
      BusinessErrorCode.brandNameTooLong => 'O nome da marca é muito longo (máximo de 100 caracteres).',
      BusinessErrorCode.brandInUse => 'Esta marca está vinculada a veículos e não pode ser excluída.',
      BusinessErrorCode.brandNotFound => 'Marca não encontrada.',
      BusinessErrorCode.vehicleBrandRequired => 'Selecione uma marca.',
      BusinessErrorCode.vehicleBrandNotFound => 'A marca selecionada não existe.',
      BusinessErrorCode.vehicleModelRequired => 'O modelo é obrigatório.',
      BusinessErrorCode.vehicleLicensePlateRequired => 'A placa é obrigatória.',
      BusinessErrorCode.vehicleLicensePlateDuplicate => 'Já existe um veículo com esta placa.',
      BusinessErrorCode.vehicleLicensePlateInvalidFormat => 'A placa deve seguir o formato ABC1234 ou ABC1D23.',
      BusinessErrorCode.vehicleYearOutOfRange => 'O ano deve estar entre 1950 e o ano atual.',
      BusinessErrorCode.vehicleDoorsInvalid => 'Informe o número de portas (maior que zero).',
      BusinessErrorCode.vehicleEngineCapacityInvalid => 'Informe as cilindradas (maior que zero).',
      BusinessErrorCode.vehicleLoadCapacityInvalid => 'Informe a capacidade de carga (maior que zero).',
      BusinessErrorCode.vehicleTypeInvalid => 'Tipo de veículo inválido.',
      BusinessErrorCode.vehicleNotFound => 'Veículo não encontrado.',
      BusinessErrorCode.requiredFieldMissing => 'Um campo obrigatório não foi preenchido.',
      BusinessErrorCode.textTooLong => 'Um dos textos informados é muito longo.',
      BusinessErrorCode.unknown => 'Ocorreu um erro. Tente novamente.',
    };
  }
}