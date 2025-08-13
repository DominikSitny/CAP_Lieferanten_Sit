using LieferantenService from './service';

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
      $Type : 'com.sap.vocabularies.UI.v1.ReferenceFacet',
      Label : 'Zertifikate',
      Target: 'zertifikate/@UI.LineItem#ZList'
    }
  ]
);

// ---- OBJECT PAGE: Tabelle Zertifikate ----
annotate LieferantenService.Zertifikate with @UI.LineItem#ZList: [
  { Value: ID,         Label: 'ID' },
  { Value: name,       Label: 'Name' },
  { Value: aussteller, Label: 'Aussteller' },
  { Value: kommentar,  Label: 'Kommentar' }
]
