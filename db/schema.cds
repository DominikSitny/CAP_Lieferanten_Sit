using {
    temporal,
    managed,
    cuid,
    // sap.common.CodeList
} from '@sap/cds/common';
using { Attachments } from '@cap-js/attachments';
namespace com.nttdata.demo;



entity Suppliers : cuid, managed {
    name        : String;
    attachments: Composition of many Attachments;
    certificate : Composition of many Certificates
                         on certificate.supplier = $self;
}

entity Certificates : cuid, managed {
    name       : String(100);
    comment  : LargeString;
    supplier  : Association to Suppliers;
}