import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import getProductImages from '@salesforce/apex/ProductImageController.getProductImages';

export default class ProductImageGallery extends LightningElement {
    @api recordId;
    @api cardTitle = 'Product Images';
    @api imageHeight = '280';

    @track images = [];
    @track isLoading = true;
    @track error = null;

    // Lightbox state
    @track lightboxOpen = false;
    @track lightboxIndex = 0;

    // ── Wire: fetch ContentDocumentLinks for this record ───────────────────
    @wire(getProductImages, { recordId: '$recordId' })
    wiredImages({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.images = data.map((img, idx) => ({
                id: img.id,
                url: img.url,
                title: img.title,
                fileType: img.fileType,
                index: idx,
                isActive: idx === 0,
                thumbnailClass: idx === 0
                    ? 'thumbnail thumbnail-active'
                    : 'thumbnail'
            }));
            this.error = null;
        } else if (error) {
            this.error = error?.body?.message || 'Unable to load product images.';
            this.images = [];
        }
    }

    // ── Computed properties ────────────────────────────────────────────────
    get hasImages() {
        return this.images && this.images.length > 0;
    }

    get isEmpty() {
        return !this.isLoading && (!this.images || this.images.length === 0) && !this.error;
    }

    get currentImage() {
        return this.images[this.lightboxIndex] || {};
    }

    get mainImageStyle() {
        return `height: ${this.imageHeight}px;`;
    }

    get lightboxClass() {
        return this.lightboxOpen ? 'lightbox-overlay lightbox-open' : 'lightbox-overlay';
    }

    get hasPrev() {
        return this.lightboxIndex > 0;
    }

    get hasNext() {
        return this.lightboxIndex < this.images.length - 1;
    }

    get imageCount() {
        return `${this.lightboxIndex + 1} / ${this.images.length}`;
    }

    // ── Active (main display) image ────────────────────────────────────────
    get activeImage() {
        return this.images.find(img => img.isActive) || this.images[0] || {};
    }

    // ── Handlers ──────────────────────────────────────────────────────────
    handleThumbnailClick(event) {
        const clickedIndex = parseInt(event.currentTarget.dataset.index, 10);
        this.images = this.images.map((img, idx) => ({
            ...img,
            isActive: idx === clickedIndex,
            thumbnailClass: idx === clickedIndex
                ? 'thumbnail thumbnail-active'
                : 'thumbnail'
        }));
    }

    handleMainImageClick(event) {
        const activeIdx = this.images.findIndex(img => img.isActive);
        this.lightboxIndex = activeIdx >= 0 ? activeIdx : 0;
        this.lightboxOpen = true;
        // Prevent scroll on body
        document.body.style.overflow = 'hidden';
    }

    handleLightboxClose() {
        this.lightboxOpen = false;
        document.body.style.overflow = '';
    }

    handleOverlayClick(event) {
        // Close only if clicking the backdrop, not the image itself
        if (event.target.classList.contains('lightbox-overlay')) {
            this.handleLightboxClose();
        }
    }

    handlePrev() {
        if (this.hasPrev) {
            this.lightboxIndex -= 1;
            this._syncActiveToLightbox();
        }
    }

    handleNext() {
        if (this.hasNext) {
            this.lightboxIndex += 1;
            this._syncActiveToLightbox();
        }
    }

    handleKeyDown(event) {
        if (!this.lightboxOpen) return;
        if (event.key === 'ArrowLeft') this.handlePrev();
        if (event.key === 'ArrowRight') this.handleNext();
        if (event.key === 'Escape') this.handleLightboxClose();
    }

    handleThumbnailDotClick(event) {
        const idx = parseInt(event.currentTarget.dataset.index, 10);
        this.lightboxIndex = idx;
        this._syncActiveToLightbox();
    }

    // ── Private helpers ────────────────────────────────────────────────────
    _syncActiveToLightbox() {
        this.images = this.images.map((img, idx) => ({
            ...img,
            isActive: idx === this.lightboxIndex,
            thumbnailClass: idx === this.lightboxIndex
                ? 'thumbnail thumbnail-active'
                : 'thumbnail'
        }));
    }

    connectedCallback() {
        this.handleKeyDown = this.handleKeyDown.bind(this);
        window.addEventListener('keydown', this.handleKeyDown);
    }

    disconnectedCallback() {
        window.removeEventListener('keydown', this.handleKeyDown);
        document.body.style.overflow = '';
    }
}
