using { Lieferant, Zertifikat } from '../db/schema';

service LieferantenService {
  entity Lieferanten  as projection on Lieferant;
  entity Zertifikate  as projection on Zertifikat;

  // Media-Endpunkte: wir exponieren content/$value implizit (siehe Handler)
}
