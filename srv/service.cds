using  {com.nttdata.demo as my} from '../db/schema';

service SupplierPortalService {
    entity Suppliers as projection on my.Suppliers;
    entity Certificates as projection on my.Certificates
}