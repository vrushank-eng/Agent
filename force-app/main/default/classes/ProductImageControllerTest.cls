/**
 * ProductImageControllerTest
 * Test coverage for ProductImageController — PLL-1107
 * Covers: happy path, empty record, blank recordId, non-image files filtered out
 */
@isTest
private class ProductImageControllerTest {

    // ── Test data setup ────────────────────────────────────────────────────
    @TestSetup
    static void makeData() {
        // Create a Product2 record to attach files to
        Product2 product = new Product2(
            Name    = 'Test Product',
            IsActive = true
        );
        insert product;

        // Insert an image ContentVersion (jpg)
        ContentVersion imageCV = new ContentVersion(
            Title           = 'Front View',
            PathOnClient    = 'front_view.jpg',
            VersionData     = Blob.valueOf('fake-image-data'),
            IsMajorVersion  = true
        );
        insert imageCV;

        // Insert a non-image ContentVersion (pdf) — should be filtered out
        ContentVersion pdfCV = new ContentVersion(
            Title           = 'Spec Sheet',
            PathOnClient    = 'spec_sheet.pdf',
            VersionData     = Blob.valueOf('fake-pdf-data'),
            IsMajorVersion  = true
        );
        insert pdfCV;

        // Get ContentDocument IDs
        ContentVersion insertedImage = [
            SELECT ContentDocumentId FROM ContentVersion WHERE Title = 'Front View' LIMIT 1
        ];
        ContentVersion insertedPdf = [
            SELECT ContentDocumentId FROM ContentVersion WHERE Title = 'Spec Sheet' LIMIT 1
        ];

        // Link image to product
        insert new ContentDocumentLink(
            ContentDocumentId = insertedImage.ContentDocumentId,
            LinkedEntityId    = product.Id,
            ShareType         = 'V',
            Visibility        = 'AllUsers'
        );

        // Link PDF to product (should be filtered by controller)
        insert new ContentDocumentLink(
            ContentDocumentId = insertedPdf.ContentDocumentId,
            LinkedEntityId    = product.Id,
            ShareType         = 'V',
            Visibility        = 'AllUsers'
        );
    }

    // ── Happy path: image files returned, PDFs filtered ───────────────────
    @isTest
    static void testGetProductImages_returnsImagesOnly() {
        Product2 product = [SELECT Id FROM Product2 LIMIT 1];

        Test.startTest();
        List<ProductImageController.ProductImageWrapper> results =
            ProductImageController.getProductImages(product.Id);
        Test.stopTest();

        System.assertEquals(1, results.size(),
            'Should return exactly 1 image (PDF should be filtered out)');
        System.assertEquals('Front View', results[0].title,
            'Returned image title should match');
        System.assert(results[0].url.contains('/sfc/servlet.shepherd/version/download/'),
            'URL should be a valid Salesforce file download path');
    }

    // ── Record with no files attached ─────────────────────────────────────
    @isTest
    static void testGetProductImages_noFiles() {
        Product2 emptyProduct = new Product2(Name = 'No Files Product', IsActive = true);
        insert emptyProduct;

        Test.startTest();
        List<ProductImageController.ProductImageWrapper> results =
            ProductImageController.getProductImages(emptyProduct.Id);
        Test.stopTest();

        System.assertEquals(0, results.size(),
            'Should return empty list when no files are attached');
    }

    // ── Blank recordId guard ──────────────────────────────────────────────
    @isTest
    static void testGetProductImages_blankRecordId() {
        Test.startTest();
        List<ProductImageController.ProductImageWrapper> results =
            ProductImageController.getProductImages('');
        Test.stopTest();

        System.assertEquals(0, results.size(),
            'Blank recordId should return empty list without error');
    }

    // ── Null recordId guard ───────────────────────────────────────────────
    @isTest
    static void testGetProductImages_nullRecordId() {
        Test.startTest();
        List<ProductImageController.ProductImageWrapper> results =
            ProductImageController.getProductImages(null);
        Test.stopTest();

        System.assertEquals(0, results.size(),
            'Null recordId should return empty list without error');
    }

    // ── Wrapper fields are all populated ─────────────────────────────────
    @isTest
    static void testWrapper_fieldsPopulated() {
        Product2 product = [SELECT Id FROM Product2 LIMIT 1];

        Test.startTest();
        List<ProductImageController.ProductImageWrapper> results =
            ProductImageController.getProductImages(product.Id);
        Test.stopTest();

        System.assertNotEquals(null, results[0].id,       'id should not be null');
        System.assertNotEquals(null, results[0].title,    'title should not be null');
        System.assertNotEquals(null, results[0].fileType, 'fileType should not be null');
        System.assertNotEquals(null, results[0].url,      'url should not be null');
    }
}
