class ApiEndpoints {
  static const String baseURL = String.fromEnvironment("baseURL",
      defaultValue: "https://api-prod.defalcor.com/api/v1");
  static const String socketURL = String.fromEnvironment("socketURL",
      defaultValue: "https://api-prod.defalcor.com");
  static const String envS3 = String.fromEnvironment("envS3");
}
