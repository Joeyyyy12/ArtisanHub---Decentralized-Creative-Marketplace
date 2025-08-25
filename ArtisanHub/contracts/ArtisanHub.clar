;; ArtisanHub - Decentralized Creative Marketplace
;; A comprehensive blockchain-based marketplace for digital creators
;; to sell products, services, and build communities with token rewards

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-input (err u204))
(define-constant err-insufficient-tokens (err u205))
(define-constant err-insufficient-funds (err u206))
(define-constant err-invalid-price (err u207))
(define-constant err-product-inactive (err u208))
(define-constant err-cannot-buy-own-product (err u209))

;; Token constants
(define-constant token-name "ArtisanHub Creator Token")
(define-constant token-symbol "AHT")
(define-constant token-decimals u6)
(define-constant token-max-supply u500000000000) ;; 500k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-first-sale u200000000) ;; 200 AHT
(define-constant reward-product-creation u50000000) ;; 50 AHT
(define-constant reward-purchase u25000000) ;; 25 AHT
(define-constant reward-review u30000000) ;; 30 AHT
(define-constant reward-referral u100000000) ;; 100 AHT

;; Platform settings
(define-constant platform-fee-rate u300) ;; 3% in basis points
(define-constant min-product-price u1000000) ;; 1 STX minimum

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-product-id uint u1)
(define-data-var next-order-id uint u1)
(define-data-var next-review-id uint u1)
(define-data-var platform-earnings uint u0)

;; Token balances
(define-map token-balances principal uint)

;; Creator profiles
(define-map creator-profiles
  principal
  {
    display-name: (string-ascii 64),
    bio: (string-ascii 512),
    specialty: (string-ascii 32),
    total-sales: uint,
    total-products: uint,
    rating: uint,
    total-reviews: uint,
    earnings: uint,
    join-date: uint,
    verified: bool,
    active: bool
  }
)

;; Product listings
(define-map products
  uint
  {
    creator: principal,
    title: (string-ascii 128),
    description: (string-ascii 1024),
    category: (string-ascii 32),
    price: uint, ;; In microSTX
    digital-asset-url: (string-ascii 256),
    preview-url: (string-ascii 256),
    tags: (string-ascii 256),
    created-date: uint,
    total-sales: uint,
    active: bool,
    featured: bool,
    average-rating: uint,
    total-reviews: uint
  }
)

;; Purchase orders
(define-map orders
  uint
  {
    product-id: uint,
    buyer: principal,
    seller: principal,
    amount-paid: uint,
    platform-fee: uint,
    purchase-date: uint,
    status: (string-ascii 16), ;; "completed", "refunded"
    access-granted: bool
  }
)

;; Product reviews
(define-map product-reviews
  uint
  {
    product-id: uint,
    reviewer: principal,
    rating: uint, ;; 1-5 stars
    review-text: (string-ascii 512),
    timestamp: uint,
    verified-purchase: bool,
    helpful-votes: uint
  }
)

;; Track user purchases to verify reviews
(define-map user-purchases
  { buyer: principal, product-id: uint }
  bool
)

;; Track user reviews per product to prevent duplicates
(define-map user-product-reviews
  { reviewer: principal, product-id: uint }
  bool
)

;; Creator collections (grouping of products)
(define-map collections
  { creator: principal, collection-name: (string-ascii 64) }
  {
    description: (string-ascii 256),
    product-ids: (list 50 uint),
    created-date: uint,
    active: bool
  }
)

;; Referral system
(define-map referrals
  { referrer: principal, referee: principal }
  {
    signup-date: uint,
    commission-earned: uint,
    active: bool
  }
)

;; Wishlist functionality
(define-map wishlists
  { user: principal, product-id: uint }
  bool
)

;; Helper function to get or create creator profile
(define-private (get-or-create-profile (creator principal))
  (match (map-get? creator-profiles creator)
    profile profile
    {
      display-name: "",
      bio: "",
      specialty: "",
      total-sales: u0,
      total-products: u0,
      rating: u0,
      total-reviews: u0,
      earnings: u0,
      join-date: stacks-block-height,
      verified: false,
      active: true
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (let (
    (sender-balance (default-to u0 (map-get? token-balances sender)))
  )
    (asserts! (is-eq tx-sender sender) err-unauthorized)
    (asserts! (>= sender-balance amount) err-insufficient-tokens)
    (try! (mint-tokens recipient amount))
    (map-set token-balances sender (- sender-balance amount))
    (print {action: "transfer", sender: sender, recipient: recipient, amount: amount, memo: memo})
    (ok true)
  )
)

;; Creator profile functions
(define-public (create-profile (display-name (string-ascii 64)) (bio (string-ascii 512)) (specialty (string-ascii 32)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len display-name) u0) err-invalid-input)
    (asserts! (> (len specialty) u0) err-invalid-input)
    
    (map-set creator-profiles tx-sender (merge profile {
      display-name: display-name,
      bio: bio,
      specialty: specialty
    }))
    
    ;; Award profile creation reward
    (try! (mint-tokens tx-sender reward-product-creation))
    
    (print {action: "profile-created", creator: tx-sender, display-name: display-name})
    (ok true)
  )
)

(define-public (update-profile (display-name (string-ascii 64)) (bio (string-ascii 512)) (specialty (string-ascii 32)))
  (let (
    (profile (unwrap! (map-get? creator-profiles tx-sender) err-not-found))
  )
    (asserts! (> (len display-name) u0) err-invalid-input)
    
    (map-set creator-profiles tx-sender (merge profile {
      display-name: display-name,
      bio: bio,
      specialty: specialty
    }))
    
    (print {action: "profile-updated", creator: tx-sender})
    (ok true)
  )
)

;; Product management functions
(define-public (create-product 
  (title (string-ascii 128)) 
  (description (string-ascii 1024)) 
  (category (string-ascii 32))
  (price uint) 
  (digital-asset-url (string-ascii 256))
  (preview-url (string-ascii 256))
  (tags (string-ascii 256)))
  (let (
    (product-id (var-get next-product-id))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    (asserts! (>= price min-product-price) err-invalid-price)
    (asserts! (> (len digital-asset-url) u0) err-invalid-input)
    
    (map-set products product-id {
      creator: tx-sender,
      title: title,
      description: description,
      category: category,
      price: price,
      digital-asset-url: digital-asset-url,
      preview-url: preview-url,
      tags: tags,
      created-date: stacks-block-height,
      total-sales: u0,
      active: true,
      featured: false,
      average-rating: u0,
      total-reviews: u0
    })
    
    ;; Update creator profile
    (map-set creator-profiles tx-sender (merge profile {
      total-products: (+ (get total-products profile) u1)
    }))
    
    ;; Award product creation reward
    (try! (mint-tokens tx-sender reward-product-creation))
    
    (var-set next-product-id (+ product-id u1))
    (print {action: "product-created", creator: tx-sender, product-id: product-id, title: title, price: price})
    (ok product-id)
  )
)

(define-public (update-product-status (product-id uint) (active bool))
  (let (
    (product (unwrap! (map-get? products product-id) err-not-found))
  )
    (asserts! (is-eq (get creator product) tx-sender) err-unauthorized)
    
    (map-set products product-id (merge product {active: active}))
    (print {action: "product-status-updated", product-id: product-id, active: active})
    (ok true)
  )
)

;; Purchase functions
(define-public (purchase-product (product-id uint))
  (let (
    (product (unwrap! (map-get? products product-id) err-not-found))
    (order-id (var-get next-order-id))
    (creator-profile (get-or-create-profile (get creator product)))
    (platform-fee (/ (* (get price product) platform-fee-rate) u10000))
    (creator-earnings (- (get price product) platform-fee))
  )
    (asserts! (get active product) err-product-inactive)
    (asserts! (not (is-eq tx-sender (get creator product))) err-cannot-buy-own-product)
    
    ;; Transfer STX from buyer to creator and platform
    (try! (stx-transfer? creator-earnings tx-sender (get creator product)))
    (try! (stx-transfer? platform-fee tx-sender contract-owner))
    
    ;; Create order record
    (map-set orders order-id {
      product-id: product-id,
      buyer: tx-sender,
      seller: (get creator product),
      amount-paid: (get price product),
      platform-fee: platform-fee,
      purchase-date: stacks-block-height,
      status: "completed",
      access-granted: true
    })
    
    ;; Mark user as having purchased this product
    (map-set user-purchases {buyer: tx-sender, product-id: product-id} true)
    
    ;; Update product statistics
    (map-set products product-id (merge product {
      total-sales: (+ (get total-sales product) u1)
    }))
    
    ;; Update creator profile
    (map-set creator-profiles (get creator product) (merge creator-profile {
      total-sales: (+ (get total-sales creator-profile) u1),
      earnings: (+ (get earnings creator-profile) creator-earnings)
    }))
    
    ;; Update platform earnings
    (var-set platform-earnings (+ (var-get platform-earnings) platform-fee))
    
    ;; Award purchase rewards
    (try! (mint-tokens tx-sender reward-purchase))
    
    ;; Award first sale reward if this is creator's first sale
    (if (is-eq (get total-sales creator-profile) u0)
      (begin
        (try! (mint-tokens (get creator product) reward-first-sale))
        true
      )
      true
    )
    
    (var-set next-order-id (+ order-id u1))
    (print {action: "product-purchased", buyer: tx-sender, product-id: product-id, order-id: order-id, price: (get price product)})
    (ok order-id)
  )
)

;; Review functions
(define-public (add-product-review (product-id uint) (rating uint) (review-text (string-ascii 512)))
  (let (
    (product (unwrap! (map-get? products product-id) err-not-found))
    (review-id (var-get next-review-id))
    (has-purchased (default-to false (map-get? user-purchases {buyer: tx-sender, product-id: product-id})))
    (creator-profile (get-or-create-profile (get creator product)))
  )
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-input)
    (asserts! (> (len review-text) u0) err-invalid-input)
    
    ;; Check if user already reviewed this product
    (asserts! (is-none (map-get? user-product-reviews {reviewer: tx-sender, product-id: product-id})) err-already-exists)
    
    ;; Add review
    (map-set product-reviews review-id {
      product-id: product-id,
      reviewer: tx-sender,
      rating: rating,
      review-text: review-text,
      timestamp: stacks-block-height,
      verified-purchase: has-purchased,
      helpful-votes: u0
    })
    
    ;; Mark that user has reviewed this product
    (map-set user-product-reviews {reviewer: tx-sender, product-id: product-id} true)
    
    ;; Update product statistics
    (let (
      (total-reviews (+ (get total-reviews product) u1))
      (new-average (/ (+ (* (get average-rating product) (get total-reviews product)) rating) total-reviews))
    )
      (map-set products product-id (merge product {
        total-reviews: total-reviews,
        average-rating: new-average
      }))
    )
    
    ;; Update creator profile statistics
    (let (
      (creator-total-reviews (+ (get total-reviews creator-profile) u1))
      (creator-new-rating (/ (+ (* (get rating creator-profile) (get total-reviews creator-profile)) rating) creator-total-reviews))
    )
      (map-set creator-profiles (get creator product) (merge creator-profile {
        total-reviews: creator-total-reviews,
        rating: creator-new-rating
      }))
    )
    
    ;; Award review reward
    (try! (mint-tokens tx-sender reward-review))
    
    (var-set next-review-id (+ review-id u1))
    (print {action: "review-added", reviewer: tx-sender, product-id: product-id, rating: rating})
    (ok review-id)
  )
)

;; Wishlist functions
(define-public (add-to-wishlist (product-id uint))
  (let (
    (product (unwrap! (map-get? products product-id) err-not-found))
  )
    (map-set wishlists {user: tx-sender, product-id: product-id} true)
    (print {action: "added-to-wishlist", user: tx-sender, product-id: product-id})
    (ok true)
  )
)

(define-public (remove-from-wishlist (product-id uint))
  (begin
    (map-delete wishlists {user: tx-sender, product-id: product-id})
    (print {action: "removed-from-wishlist", user: tx-sender, product-id: product-id})
    (ok true)
  )
)

;; Collection functions
(define-public (create-collection (collection-name (string-ascii 64)) (description (string-ascii 256)) (product-ids (list 50 uint)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len collection-name) u0) err-invalid-input)
    (asserts! (> (len product-ids) u0) err-invalid-input)
    
    ;; Verify all products belong to the creator
    (asserts! (fold check-product-ownership product-ids true) err-unauthorized)
    
    (map-set collections {creator: tx-sender, collection-name: collection-name} {
      description: description,
      product-ids: product-ids,
      created-date: stacks-block-height,
      active: true
    })
    
    (print {action: "collection-created", creator: tx-sender, collection-name: collection-name})
    (ok true)
  )
)

;; Helper function to check product ownership
(define-private (check-product-ownership (product-id uint) (acc bool))
  (match (map-get? products product-id)
    product (and acc (is-eq (get creator product) tx-sender))
    false
  )
)

;; Referral functions
(define-public (add-referral (referee principal))
  (let (
    (existing-referral (map-get? referrals {referrer: tx-sender, referee: referee}))
  )
    (asserts! (not (is-eq tx-sender referee)) err-invalid-input)
    (asserts! (is-none existing-referral) err-already-exists)
    
    (map-set referrals {referrer: tx-sender, referee: referee} {
      signup-date: stacks-block-height,
      commission-earned: u0,
      active: true
    })
    
    ;; Award referral reward
    (try! (mint-tokens tx-sender reward-referral))
    
    (print {action: "referral-added", referrer: tx-sender, referee: referee})
    (ok true)
  )
)

;; Admin functions
(define-public (verify-creator (creator principal))
  (let (
    (profile (unwrap! (map-get? creator-profiles creator) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set creator-profiles creator (merge profile {verified: true}))
    (print {action: "creator-verified", creator: creator})
    (ok true)
  )
)

(define-public (feature-product (product-id uint) (featured bool))
  (let (
    (product (unwrap! (map-get? products product-id) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set products product-id (merge product {featured: featured}))
    (print {action: "product-featured", product-id: product-id, featured: featured})
    (ok true)
  )
)

(define-public (withdraw-platform-earnings (amount uint))
  (let (
    (current-earnings (var-get platform-earnings))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= amount current-earnings) err-insufficient-funds)
    
    (try! (stx-transfer? amount contract-owner tx-sender))
    (var-set platform-earnings (- current-earnings amount))
    
    (print {action: "earnings-withdrawn", amount: amount})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-creator-profile (creator principal))
  (map-get? creator-profiles creator)
)

(define-read-only (get-product (product-id uint))
  (map-get? products product-id)
)

(define-read-only (get-order (order-id uint))
  (map-get? orders order-id)
)

(define-read-only (get-product-review (review-id uint))
  (map-get? product-reviews review-id)
)

(define-read-only (has-user-purchased (buyer principal) (product-id uint))
  (is-some (map-get? user-purchases {buyer: buyer, product-id: product-id}))
)

(define-read-only (has-user-reviewed-product (reviewer principal) (product-id uint))
  (is-some (map-get? user-product-reviews {reviewer: reviewer, product-id: product-id}))
)

(define-read-only (is-in-wishlist (user principal) (product-id uint))
  (default-to false (map-get? wishlists {user: user, product-id: product-id}))
)

(define-read-only (get-collection (creator principal) (collection-name (string-ascii 64)))
  (map-get? collections {creator: creator, collection-name: collection-name})
)

(define-read-only (get-referral (referrer principal) (referee principal))
  (map-get? referrals {referrer: referrer, referee: referee})
)

(define-read-only (get-platform-earnings)
  (ok (var-get platform-earnings))
)

(define-read-only (get-next-product-id)
  (ok (var-get next-product-id))
)

(define-read-only (get-next-order-id)
  (ok (var-get next-order-id))
)

(define-read-only (get-next-review-id)
  (ok (var-get next-review-id))
)