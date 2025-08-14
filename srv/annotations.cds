using LieferantenService from '../srv/service';  

// ---- LIST REPORT: Lieferanten ----
annotate LieferantenService.Lieferanten with @(
  UI.HeaderInfo: {
    TypeName       : 'Lieferant',
    TypeNamePlural : 'Lieferanten',
    Title          : { Value: ID }
  },
  UI.LineItem: [
    { Value: ID, Label: 'Lieferanten-ID' }
  ],
  UI.Facets: [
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
    { $Type: 'UI.DataField', Value: name,       Label: 'Zertifikat' },
    { $Type: 'UI.DataField', Value: aussteller, Label: 'Aussteller' },
    { $Type: 'UI.DataField', Value: contentType,Label: 'Typ' },
    // "Öffnen/Download" als Link (öffnet contentUrl)
    { $Type: 'UI.DataFieldWithUrl',
      Label: 'Öffnen',
      Value: contentUrl,            // URL
      UrlContent: 'Download / Öffnen' // Link-Text in der Tabelle
    },
    // Kommentar als eigene Spalte (mehrzeilig wird in OP automatisch umgebrochen)
    { $Type: 'UI.DataField', Value: kommentar,  Label: 'Kommentar' }
  ],

  // Optional: Felder auf der Zertifikats-Detailseite oben anzeigen
  UI.Identification: [
    { $Type: 'UI.DataField', Value: name,       Label: 'Zertifikat' },
    { $Type: 'UI.DataField', Value: aussteller, Label: 'Aussteller' },
    { $Type: 'UI.DataField', Value: contentType,Label: 'Dateityp' },
    { $Type: 'UI.DataFieldWithUrl',
      Label: 'Datei',
      Value: contentUrl,
      UrlContent: 'Download'
    },
    { $Type: 'UI.DataField', Value: kommentar,  Label: 'Kommentar' }
  ]
);
