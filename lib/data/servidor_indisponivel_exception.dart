class ServidorIndisponivelException implements Exception {
  final String mensagem;

  ServidorIndisponivelException(this.mensagem);
  
  @override 
  String toString() => mensagem;
}