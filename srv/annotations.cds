using LieferantenService from '../srv/service';  
using { Zertifikat } from '../db/schema';

// ---- LIST REPORT: Lieferanten ----
annotate LieferantenService.Lieferanten with @(
  UI.HeaderInfo: {
    TypeName       : 'Lieferant',
    TypeNamePlural : 'Lieferanten',
    Title          : { Value: ID }
  },
  UI.LineItem: [
    { Value: ID, Label: 'Lieferanten-ID' },
    { Value: name, Label: 'Name des Lieferanten'}
  ],
  UI.Identification: [
    { $Type: 'UI.DataField', Value: name, Label: 'Name' }
  ],
  UI.FieldGroup#Main: {
    Data: [
      { $Type: 'UI.DataField', Value: name, Label: 'Name' }
    ]
  },
  UI.Facets: [
     { $Type: 'UI.ReferenceFacet', Label: 'Stammdaten', Target: '@UI.FieldGroup#Main' },
    {
      $Type : 'UI.ReferenceFacet',
      Label : 'Zertifikate',
      Target: 'zertifikate/@UI.LineItem'
    }
  ]
);

// ---- OBJECT PAGE: Tabelle Zertifikate ----
// ---------- Zertifikate (Header + LineItem hübsch formatiert)
annotate LieferantenService.Zertifikate with @(

  UI.HeaderInfo: {
    TypeName: 'Zertifikat',
    TypeNamePlural: 'Zertifikate',
    Title:       { Value: name },
    Description: { Value: aussteller }
  },

  // Spalten in der Kind-Tabelle auf der Lieferanten-OP
  UI.LineItem: [
    { $Type: 'UI.DataField', Value: name, Label: 'Zertifikat' },
    { $Type: 'UI.DataField', Value: aussteller, Label: 'Aussteller' },
    { $Type: 'UI.DataField', Value: contentType, Label: 'Typ' },
    { $Type: 'UI.DataFieldWithUrl',
      Label: 'Öffnen',
      Value: 'Download',   // Link-Text
      Url:   'content/$value'  // << direkte Stream-URL, kein contentUrl nötig
    },
    { $Type: 'UI.DataField', Value: kommentar, Label: 'Kommentar' },
    { $Type: 'UI.DataField', Value: validFrom, Label: 'Gültig ab' },
    { $Type: 'UI.DataField', Value: validTo, Label: 'Gültig bis' }
  ],

  // CREATE/EDIT Form - definiert welche Felder im Dialog erscheinen
  UI.FieldGroup#Details: {
    Data: [
      { $Type: 'UI.DataField', Value: name, Label: 'Zertifikatsname' },
      { $Type: 'UI.DataField', Value: aussteller, Label: 'Aussteller' },
      { $Type: 'UI.DataField', Value: kommentar, Label: 'Kommentar' },
      { $Type: 'UI.DataField', Value: validFrom, Label: 'Gültig ab' },
      { $Type: 'UI.DataField', Value: validTo, Label: 'Gültig bis' }
    ]
  },

  UI.Facets: [
    {
      $Type: 'UI.ReferenceFacet',
      Label: 'Zertifikat Details',
      Target: '@UI.FieldGroup#Details'
    }
  ],

  // Optional: Felder auf der Zertifikats-Detailseite oben anzeigen
  UI.Identification: [
    { $Type: 'UI.DataField', Value: name, Label: 'Zertifikat' },
    { $Type: 'UI.DataField', Value: aussteller, Label: 'Aussteller' },
    { $Type: 'UI.DataField', Value: contentType, Label: 'Dateityp' },
    { $Type: 'UI.DataFieldWithUrl',
      Label: 'Datei',
      Value: 'Download',
      Url: 'content/$value'
    },
    { $Type: 'UI.DataField', Value: kommentar, Label: 'Kommentar' },
    { $Type: 'UI.DataField', Value: validFrom, Label: 'Gültig ab' },
    { $Type: 'UI.DataField', Value: validTo, Label: 'Gültig bis' }
  ]
);

// Feldvalidierung und -verhalten
annotate LieferantenService.Zertifikate with {
  name @(
    title: 'Zertifikatsname',
    Common.FieldControl: #Mandatory
  );
  aussteller @(
    title: 'Aussteller',
    Common.FieldControl: #Mandatory
  );
  kommentar @(
    title: 'Kommentar',
    UI.MultiLineText: true
  );
  validFrom @(
    title: 'Gültig ab'
  );
  validTo @(
    title: 'Gültig bis'
  );
};

// Standard-Werte beim Anlegen
annotate Zertifikat with {
  validFrom @cds.on.insert : $now;
  validTo   @cds.on.insert : '9999-12-31T23:59:59Z';
  contentType @cds.on.insert : 'application/pdf';
};