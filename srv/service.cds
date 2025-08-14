// srv/service.cds
using { Lieferant as DbLieferant, Zertifikat } from '../db/schema';

annotate LieferantenService.Lieferanten with @Capabilities.UpdateRestrictions: { Updatable: true };
annotate LieferantenService.Lieferanten with @Capabilities.InsertRestrictions: { Insertable: true };

annotate LieferantenService.Zertifikate with @Capabilities.UpdateRestrictions: { Updatable: true };
annotate LieferantenService.Zertifikate with @Capabilities.InsertRestrictions: { Insertable: true };


service LieferantenService {

  @odata.draft.enabled
  entity Lieferanten as projection on DbLieferant {
    *,
    zertifikate : redirected to Zertifikate
  };

  entity Zertifikate as projection on Zertifikat {
    *,
    lieferant : redirected to Lieferanten
  };
}
