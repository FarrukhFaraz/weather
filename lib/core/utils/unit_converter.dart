class UnitConverter {
  static double kelvinToCelsius(double kelvin) => kelvin - 273.15;

  static double kelvinToFahrenheit(double kelvin) =>
      (kelvin - 273.15) * 9 / 5 + 32;

  static String formatTemp(double kelvin, String unit) {
    final value =
        unit == 'F' ? kelvinToFahrenheit(kelvin) : kelvinToCelsius(kelvin);
    return value.toStringAsFixed(0);
  }
}
