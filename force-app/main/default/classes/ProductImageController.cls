/**
 * ProductImageController
 * Fetches image files (ContentDocumentLinks) attached to a record.
 * Returns only image file types for use by the productImageGallery LWC.
 *
 * PLL-1107 — Product Image Display Component
 * Prepared by: Pivotal Leap
 */
public with sharing class ProductImageController {

    // Supported image MIME types
    private static final Set<String> IMAGE_FILE_TYPES = new Set<String>{
        'jpg', 'jpeg', 'png', 'gif', 'webp', 'svg', 'bmp'
    };

    /**
     * Returns a list of image file metadata for a given record.
     * Called by productImageGallery LWC via @wire.
     *
     * @param recordId  The Salesforce record ID to fetch images for
     * @return          List of ProductImageWrapper containing image metadata
     */
    @AuraEnabled(cacheable=true)
    public static List<ProductImageWrapper> getProductImages(String recordId) {
        if (String.isBlank(recordId)) {
            return new List<ProductImageWrapper>();
        }

        List<ProductImageWrapper> results = new List<ProductImageWrapper>();

        try {
            // Query ContentDocumentLinks for the record, join to ContentDocument
            List<ContentDocumentLink> links = [
                SELECT
                    ContentDocument.Id,
                    ContentDocument.Title,
                    ContentDocument.FileType,
                    ContentDocument.FileExtension,
                    ContentDocument.LatestPublishedVersionId,
                    ContentDocument.ContentSize,
                    ContentDocument.CreatedDate
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :recordId
                AND ContentDocument.FileType IN :IMAGE_FILE_TYPES
                ORDER BY ContentDocument.CreatedDate DESC
                LIMIT 50
            ];

            for (ContentDocumentLink link : links) {
                ContentDocument doc = link.ContentDocument;

                // Build the public file download URL for the latest version
                String fileUrl = '/sfc/servlet.shepherd/version/download/'
                    + doc.LatestPublishedVersionId;

                results.add(new ProductImageWrapper(
                    doc.Id,
                    doc.Title,
                    doc.FileType,
                    fileUrl
                ));
            }

        } catch (QueryException e) {
            throw new AuraHandledException(
                'Error retrieving product images: ' + e.getMessage()
            );
        }

        return results;
    }

    /**
     * Wrapper class — serialised to JSON and consumed by the LWC
     */
    public class ProductImageWrapper {
        @AuraEnabled public String id        { get; set; }
        @AuraEnabled public String title     { get; set; }
        @AuraEnabled public String fileType  { get; set; }
        @AuraEnabled public String url       { get; set; }

        public ProductImageWrapper(
            String id,
            String title,
            String fileType,
            String url
        ) {
            this.id       = id;
            this.title    = title;
            this.fileType = fileType;
            this.url      = url;
        }
    }
}
