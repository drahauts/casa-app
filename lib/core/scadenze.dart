/// Differenza fra giorni di calendario, indipendente dall'ora e dall'ora legale.
int giorniAllaScadenza(DateTime scadenza, DateTime oggi) => DateTime.utc(
  scadenza.year,
  scadenza.month,
  scadenza.day,
).difference(DateTime.utc(oggi.year, oggi.month, oggi.day)).inDays;
