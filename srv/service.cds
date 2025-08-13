using { Lieferant as DbLieferant, Zertifikat } from '../db/schema';

service LieferantenService {
  entity Lieferanten as projection on DbLieferant {
    *,                 // alle Felder
    zertifikate        // << die Navigation MUSS hier drinstehen
  };
  entity Zertifikate as projection on Zertifikat;
}
