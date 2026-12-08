import 'package:flutter_application_1/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.name', () {
    test('rechaza vacío y nombres muy cortos', () {
      expect(Validators.name(null), isNotNull);
      expect(Validators.name('   '), isNotNull);
      expect(Validators.name('Al'), isNotNull);
    });

    test('acepta un nombre válido', () {
      expect(Validators.name('Luis Rodríguez'), isNull);
    });
  });

  group('Validators.email', () {
    test('rechaza correos inválidos', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('sin-arroba.com'), isNotNull);
      expect(Validators.email('usuario@dominio'), isNotNull);
    });

    test('acepta correos válidos, ignorando espacios', () {
      expect(Validators.email('agricultor@finca.com'), isNull);
      expect(Validators.email('  nombre.apellido@correo.ec  '), isNull);
    });
  });

  group('Validators.password', () {
    test('exige al menos 6 caracteres', () {
      expect(Validators.password(null), isNotNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('compara con la contraseña original', () {
      final validator = Validators.confirmPassword(() => 'secreta1');
      expect(validator(''), isNotNull);
      expect(validator('otra123'), 'Las contraseñas no coinciden');
      expect(validator('secreta1'), isNull);
    });
  });
}
