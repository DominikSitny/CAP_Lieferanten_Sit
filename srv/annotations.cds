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
annotate LieferantenService.Zertifikate with @UI.LineItem: [
  { $Type: 'UI.DataField', Value: name },
  { $Type: 'UI.DataField', Value: aussteller },
  { $Type: 'UI.DataField', Value: kommentar }
]

