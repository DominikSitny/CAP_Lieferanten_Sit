using { temporal } from '@sap/cds/common';

aspect Documents {
  key ID          : UUID;
      content     : LargeBinary;
      contentType : String @Core.MediaType;
}

entity Lieferant {
  key ID : UUID;
      zertifikate : Composition of many Zertifikat
        on zertifikate.lieferant = $self;
}

entity Zertifikat : Documents, temporal {
  name       : String(100) not null;  
  aussteller : String(100) not null;
  kommentar  : LargeString;
  lieferant  : Association to Lieferant;
}
