package br.com.saudeemdia.domain

object MedicalCatalog {
    val specialties = listOf(
        "Acupuntura", "Alergia e Imunologia", "Anestesiologia", "Angiologia",
        "Cardiologia", "Cirurgia Cardiovascular", "Cirurgia Geral", "Cirurgia Pediátrica",
        "Cirurgia Plástica", "Cirurgia Torácica", "Cirurgia Vascular", "Clínica Médica",
        "Coloproctologia", "Dermatologia", "Endocrinologia e Metabologia", "Endoscopia",
        "Gastroenterologia", "Genética Médica", "Geriatria", "Ginecologia e Obstetrícia",
        "Hematologia e Hemoterapia", "Homeopatia", "Infectologia", "Mastologia",
        "Medicina de Família e Comunidade", "Medicina do Trabalho", "Medicina Esportiva",
        "Medicina Física e Reabilitação", "Medicina Intensiva", "Nefrologia",
        "Neurocirurgia", "Neurologia", "Nutrologia", "Oftalmologia", "Oncologia Clínica",
        "Ortopedia e Traumatologia", "Otorrinolaringologia", "Patologia", "Pediatria",
        "Pneumologia", "Psiquiatria", "Radiologia e Diagnóstico por Imagem",
        "Reumatologia", "Urologia", "Odontologia", "Psicologia", "Fisioterapia",
        "Fonoaudiologia", "Nutrição", "Enfermagem"
    ).sorted()

    val commonOperators = listOf(
        "Amil", "Assim Saúde", "Bradesco Saúde", "Geap", "Hapvida / NotreDame",
        "MedSênior", "Porto Seguro Saúde", "Prevent Senior", "Saúde Caixa",
        "Saúde Petrobras", "SulAmérica", "Unimed", "Allianz", "Postal Saúde",
        "São Francisco Saúde", "Particular / sem convênio", "Outro"
    ).sorted()
}
