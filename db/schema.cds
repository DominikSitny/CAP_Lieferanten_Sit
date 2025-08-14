using { temporal } from '@sap/cds/common';

aspect Documents {
  key ID : UUID;
      content     : LargeBinary @Core.MediaType : contentType;
      contentType : String; // z. B. 'application/pdf'
}

entity Lieferant {
  key ID : UUID;
  name:String(100);
      zertifikate : Composition of many Zertifikat
        on zertifikate.lieferant = $self;
}

entity Zertifikat : Documents, temporal {
  name       : String(100) not null;  
  aussteller : String(100) not null;
  kommentar  : LargeString;
  lieferant  : Association to Lieferant;
  virtual contentUrl : String; // nur für UI
}
