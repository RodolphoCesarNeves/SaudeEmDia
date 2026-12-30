class HealthProvider {
  final String cnes, name, address, city, uf, phone;
  final List<String> acceptedHealthPlans;

  const HealthProvider({
    required this.cnes,
    required this.name,
    required this.address,
    required this.city,
    required this.uf,
    required this.phone,
    this.acceptedHealthPlans = const [],
  });

  factory HealthProvider.fromJson(Map<String, dynamic> json) => HealthProvider(
    cnes: '${json['CO_CNES'] ?? json['cnes'] ?? ''}',
    name: '${json['NO_FANTASIA'] ?? json['NO_RAZAO_SOCIAL'] ?? json['name'] ?? 'Estabelecimento de saúde'}',
    address: json['address'] != null
        ? '${json['address']}'
        : [json['NO_LOGRADOURO'], json['NU_ENDERECO'], json['NO_BAIRRO']]
            .where((value) => value != null && value.toString().trim().isNotEmpty)
            .join(', '),
    city: '${json['NO_MUNICIPIO'] ?? json['city'] ?? ''}',
    uf: '${json['SG_UF'] ?? json['uf'] ?? ''}',
    phone: '${json['NU_TELEFONE'] ?? json['phone'] ?? ''}',
    acceptedHealthPlans: (json['acceptedHealthPlans'] as List?)
            ?.whereType<String>()
            .toList() ??
        const [],
  );

  Map<String, dynamic> toJson() => {
    'cnes': cnes,
    'name': name,
    'address': address,
    'city': city,
    'uf': uf,
    'phone': phone,
    'acceptedHealthPlans': acceptedHealthPlans,
  };
}
