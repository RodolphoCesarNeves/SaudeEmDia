class HealthProvider {
  final String cnes, name, address, city, uf, phone;
  const HealthProvider({required this.cnes, required this.name, required this.address, required this.city, required this.uf, required this.phone});
  factory HealthProvider.fromJson(Map<String, dynamic> j) => HealthProvider(
    cnes: '${j['CO_CNES'] ?? ''}',
    name: '${j['NO_FANTASIA'] ?? j['NO_RAZAO_SOCIAL'] ?? 'Estabelecimento de saúde'}',
    address: [j['NO_LOGRADOURO'], j['NU_ENDERECO'], j['NO_BAIRRO']].where((x) => x != null && x.toString().trim().isNotEmpty).join(', '),
    city: '${j['NO_MUNICIPIO'] ?? ''}', uf: '${j['SG_UF'] ?? ''}', phone: '${j['NU_TELEFONE'] ?? ''}',
  );
}
