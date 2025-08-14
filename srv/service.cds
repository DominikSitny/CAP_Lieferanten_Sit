using { Lieferant as DbLieferant, Zertifikat } from '../db/schema';

service LieferantenService {
  @odata.draft.enabled     
  entity Lieferanten as projection on DbLieferant {
    *,
    zertifikate : redirected to Zertifikate
  };
   entity Zertifikate as projection on Zertifikat {
    *,
    // (optional) Backlink ebenfalls auf Service-Entity umbiegen
    lieferant : redirected to Lieferanten
  };
}

