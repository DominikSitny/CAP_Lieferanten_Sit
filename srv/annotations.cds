using LieferantenService from './service';

annotate LieferantenService.Zertifikate with @UI.LineItem: [
  { Value: ID },
  { Value: name },
  { Value: aussteller },
  { Value: contentUrl, Label: 'Dokument', ![@UI.Importance]: #High,
    $Type: 'com.sap.vocabularies.UI.v1.DataFieldWithUrl', Url: contentUrl }
];
