using SupplierPortalService as service from '../../srv/service';
using from '../../db/schema';

annotate service.Suppliers with @odata.draft.enabled;

annotate service.Suppliers with @(
    UI.HeaderInfo                          : {
        TypeName      : '{@i18n>lblListSupplier}',
        TypeNamePlural: '{@i18n>lblListSupplierPlural}',
        Title         : {
            $Type: 'UI.DataField',
            Value: name,
        },
    // Later we will add description
    // Description   : {
    //     $Type: 'UI.DataField',
    //     Value: ID
    // }
    },
    UI.SelectionFields                     : [name
                                                  //here you can add mode filters
                                             ],
    UI.LineItem                            : [
        {
            $Type                : 'UI.DataField',
            Value                : ID,
            ![@HTML5.CssDefaults]: {width: '30%'}
        },
        {
            $Type                : 'UI.DataField',
            Value                : name,
            ![@HTML5.CssDefaults]: {width: '70%'}
        },
    ],
    UI.Facets                              : [
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'GeneralInformaitionFacet',
            Label : '{@i18n>lblGeneralInformaitionFacet}',
            Target: '@UI.FieldGroup#GeneralInformaitionFacet',
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'CertificatesFacet',
            Label : '{i18n>lblCertificatesFacet}',
            Target: 'certificate/@UI.LineItem#CertificatesFacet',
        },
    ],

    UI.FieldGroup #GeneralInformaitionFacet: {
        $Type: 'UI.FieldGroupType',
        Data : [{
            $Type: 'UI.DataField',
            Value: name
        }
        // add more info
        ],
    },
);


annotate service.Certificates with @(
    UI.LineItem #CertificatesFacet         : [
        {
            $Type                : 'UI.DataField',
            Value                : name,
            ![@HTML5.CssDefaults]: {width: '30%'}
        },
        {
            $Type                : 'UI.DataField',
            Value                : comment,
            ![@HTML5.CssDefaults]: {width: '70%'}
        },
    ],
    UI.Facets                              : [{
        $Type : 'UI.ReferenceFacet',
        ID    : 'GeneralInformaitionFacet',
        Label : '{@i18n>lblGeneralInformaitionFacet}',
        Target: '@UI.FieldGroup#GeneralInformaitionFacet',
    }, ],

    UI.FieldGroup #GeneralInformaitionFacet: {
        $Type: 'UI.FieldGroupType',
        Data : [
            {
                $Type: 'UI.DataField',
                Value: name
            },
            {
                $Type: 'UI.DataField',
                Value: comment,
            },
        ],
    },
)
