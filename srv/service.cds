using { Lieferant as DbLieferant, Zertifikat } from '../db/schema';

service LieferantenService {
  entity Lieferanten as projection on DbLieferant {
    *,
    zertifikate
  };
  entity Zertifikate as projection on Zertifikat;
}

