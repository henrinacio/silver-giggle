# Gerenciamento de Veículos

Projeto desenvolvido com Flutter 3.50.3

## Executando

```bash
flutter pub get
```

### Web
```bash
flutter run -d chrome
```

### Mobile
```bash
flutter run -d <device-id>
```

## Testes unitários

Os dois testes ficam em `test/services` e usam repositórios simulados com `mocktail`.


| Teste | Regra validada |
|---|---|
| `brand_service_test.dart` (nome vazio) | Nome de marca obrigatório |
| `vehicle_service_test.dart` (sem marca) | Veículo deve possuir marca |

## Executando os testes

```bash
flutter test
```

## Observação

- A aplicação foi validada na web.