class HealthProvider {
  final String cnes, name, address, city, uf, phone;
  const HealthProvider({
    required this.cnes,
    required this.name,
    required this.address,
    required this.city,
    required this.uf,
    required this.phone,
  });

  factory HealthProvider.fromJson(Map<String, dynamic> j) => HealthProvider(
        cnes: '${j['CO_CNES'] ?? j['cnes'] ?? ''}',
        name: '${j['NO_FANTASIA'] ?? j['NO_RAZAO_SOCIAL'] ?? j['name'] ?? 'Estabelecimento de saúde'}',
        address: j['address'] != null
            ? '${j['address']}'
            : [j['NO_LOGRADOURO'], j['NU_ENDERECO'], j['NO_BAIRRO']]
                .where((x) => x != null && x.toString().trim().isNotEmpty)
                .join(', '),
        city: '${j['NO_MUNICIPIO'] ?? j['city'] ?? ''}',
        uf: '${j['SG_UF'] ?? j['uf'] ?? ''}',
        phone: '${j['NU_TELEFONE'] ?? j['phone'] ?? ''}',
      );

  Map<String, dynamic> toJson() => {
        'cnes': cnes,
        'name': name,
        'address': address,
        'city': city,
        'uf': uf,
        'phone': phone,
      };
}
