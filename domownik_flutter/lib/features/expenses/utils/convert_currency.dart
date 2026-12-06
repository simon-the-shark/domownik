/// [grosze] of a foreign currency in złoty grosze at [rate] złoty per unit.
int convertToPln(int grosze, double rate) => (grosze * rate).round();
