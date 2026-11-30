/// Formata [valor] com [casas] decimais usando vírgula como separador
/// decimal, conforme o português brasileiro (RI-08): 1.5 → "1,5".
String formatDecimal(num valor, int casas) =>
    valor.toStringAsFixed(casas).replaceAll('.', ',');
