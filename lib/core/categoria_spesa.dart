/// Le 8 categorie di spesa (spec principale §7.3).
enum CategoriaSpesa {
  affitto('Affitto'),
  condominio('Condominio'),
  luce('Luce'),
  gas('Gas'),
  acqua('Acqua'),
  internet('Internet'),
  manutenzione('Manutenzione'),
  altro('Altro');

  const CategoriaSpesa(this.etichetta);

  /// Il nome da mostrare nell'interfaccia.
  final String etichetta;
}
