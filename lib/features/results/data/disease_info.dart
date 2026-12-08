import '../../detection/models/disease_type.dart';

class DiseaseGuide {
  final List<String> actions;
  final List<String> prevention;
  final List<String> whenToConsult;

  const DiseaseGuide({
    required this.actions,
    required this.prevention,
    required this.whenToConsult,
  });
}

class DiseaseGuides {
  DiseaseGuides._();

  static const String disclaimer =
      'Orientación general. La app puede equivocarse: confirma el '
      'diagnóstico con un técnico agrícola antes de aplicar cualquier '
      'producto, usa solo los autorizados por la autoridad agrícola '
      '(en Ecuador, Agrocalidad) y sigue siempre la etiqueta.';

  static DiseaseGuide of(DiseaseType disease) {
    switch (disease) {
      case DiseaseType.piricularia:
        return _piricularia;
      case DiseaseType.helminthosporium:
        return _helminthosporium;
      case DiseaseType.bacteriosis:
        return _bacteriosis;
      case DiseaseType.healthy:
        return _healthy;
    }
  }

  static const DiseaseGuide _piricularia = DiseaseGuide(
    actions: [
      'Recorre el lote y marca las zonas con manchas para saber cuánto se '
          'extiende.',
      'No apliques más nitrógeno por ahora: el exceso favorece la '
          'enfermedad.',
      'Mantén el riego o la lámina de agua pareja; evita que el suelo se '
          'seque.',
      'Pide a un técnico que valore si hace falta un fungicida autorizado, '
          'y aplícalo solo siguiendo la etiqueta (dosis, momento y período '
          'de carencia).',
    ],
    prevention: [
      'Usa semilla certificada y variedades con buena resistencia.',
      'Reparte el nitrógeno en varias aplicaciones y sin excederte.',
      'Evita siembras muy densas: más aire entre las plantas reduce la '
          'humedad.',
      'Retira malezas y restos de cosecha infectados.',
      'Revisa el cultivo cada semana, sobre todo en épocas húmedas.',
    ],
    whenToConsult: [
      'Las manchas se extienden rápido en pocos días.',
      'Aparecen manchas en el cuello de la panícula o en las espigas.',
      'Hay varias zonas del lote afectadas.',
    ],
  );

  static const DiseaseGuide _helminthosporium = DiseaseGuide(
    actions: [
      'Revisa si las plantas muestran estrés: hojas amarillentas, poco '
          'vigor o suelo pobre.',
      'Haz un análisis de suelo con apoyo técnico: la falta de nutrientes '
          '(potasio, nitrógeno o silicio) favorece esta enfermedad.',
      'Evita que las plantas pasen sed: el estrés por falta de agua '
          'aumenta el daño.',
      'Si el ataque es fuerte, consulta a un técnico sobre un fungicida '
          'autorizado y aplícalo según la etiqueta.',
    ],
    prevention: [
      'Usa semilla sana o tratada y variedades tolerantes.',
      'Mantén una fertilización equilibrada, guiada por un análisis de '
          'suelo.',
      'Maneja bien el agua durante todo el ciclo.',
      'Elimina malezas y restos de cosecha del ciclo anterior.',
    ],
    whenToConsult: [
      'Las manchas cubren buena parte de las hojas.',
      'También aparecen manchas en los granos.',
      'El lote pierde vigor o crece de forma despareja.',
    ],
  );

  static const DiseaseGuide _bacteriosis = DiseaseGuide(
    actions: [
      'Marca la zona afectada y evita mover tierra, agua o herramientas '
          'desde ahí hacia lotes sanos.',
      'No apliques más nitrógeno: el exceso favorece a la bacteria.',
      'Consulta a un técnico lo antes posible: no suele haber un '
          'tratamiento curativo eficaz y el manejo se centra en controlar '
          'el avance.',
      'Anota la fecha y la zona para dar seguimiento en el historial.',
    ],
    prevention: [
      'Usa semilla certificada y sana: la bacteria puede venir en la '
          'semilla.',
      'Evita el exceso de nitrógeno y las siembras muy densas.',
      'Programa la siembra para que la floración no coincida con los '
          'períodos más calurosos y húmedos.',
      'Limpia herramientas y maquinaria al pasar de un lote a otro.',
      'Retira los restos de cosecha de lotes afectados.',
    ],
    whenToConsult: [
      'Notas manchas o decoloración en espigas o granos.',
      'Hay espigas vacías o granos dañados.',
      'El problema aumenta de una semana a otra.',
    ],
  );

  static const DiseaseGuide _healthy = DiseaseGuide(
    actions: [
      'La hoja no muestra síntomas visibles de las enfermedades que '
          'evalúa la app.',
      'Sigue recorriendo el lote con regularidad.',
      'Si ves manchas nuevas en otras hojas, analízalas también.',
    ],
    prevention: [
      'Revisa el cultivo cada semana y fotografía las hojas sospechosas.',
      'Mantén una fertilización equilibrada y un buen manejo del agua.',
      'Usa semilla sana y elimina malezas y restos de cosecha.',
      'Registra tus análisis para ver cómo evoluciona el lote.',
    ],
    whenToConsult: [
      'Aparecen manchas o cambios de color que la app no reconoce.',
      'Varias plantas muestran amarillamiento o poco vigor.',
      'Dudas del resultado: ante la duda, confirma con un técnico.',
    ],
  );
}
