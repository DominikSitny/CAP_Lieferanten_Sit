using {
    temporal,
    managed,
    cuid,
    // sap.common.CodeList
} from '@sap/cds/common';
namespace com.nttdata.demo;

entity Suppliers : cuid, managed {
    name        : String;
    certificate : Composition of many Certificates
                         on certificate.supplier = $self;
}

entity Certificates : cuid, managed {
    name       : String(100);
    comment  : LargeString;
    supplier  : Association to Suppliers;
}