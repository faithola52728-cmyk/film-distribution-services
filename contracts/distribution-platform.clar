(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-territory-conflict (err u103))

(define-map film-catalog
  { film-id: uint }
  {
    title: (string-utf8 100),
    producer: principal,
    distributor: principal,
    genre: (string-ascii 30),
    release-date: uint,
    total-revenue: uint,
    created-at: uint
  }
)

(define-map territory-rights
  { film-id: uint, territory: (string-ascii 50) }
  {
    licensee: principal,
    license-fee: uint,
    revenue-share: uint,
    start-date: uint,
    end-date: uint,
    exclusive: bool
  }
)

(define-map marketing-campaigns
  { campaign-id: uint }
  {
    film-id: uint,
    territory: (string-ascii 50),
    budget: uint,
    spend: uint,
    manager: principal,
    active: bool
  }
)

(define-map revenue-collections
  { film-id: uint, territory: (string-ascii 50), period: uint }
  {
    box-office: uint,
    streaming: uint,
    other: uint,
    collected-at: uint
  }
)

(define-data-var next-film-id uint u1)
(define-data-var next-campaign-id uint u1)

(define-public (register-film (title (string-utf8 100)) (producer principal) (genre (string-ascii 30)) (release-date uint))
  (let ((film-id (var-get next-film-id)))
    (begin
      (map-set film-catalog
        { film-id: film-id }
        {
          title: title,
          producer: producer,
          distributor: tx-sender,
          genre: genre,
          release-date: release-date,
          total-revenue: u0,
          created-at: stacks-block-height
        }
      )
      (var-set next-film-id (+ film-id u1))
      (ok film-id)
    )
  )
)

(define-public (license-territory (film-id uint) (territory (string-ascii 50)) (licensee principal) (fee uint) (revenue-share uint) (duration uint) (exclusive bool))
  (if (and
        (is-some (map-get? film-catalog { film-id: film-id }))
        (is-none (map-get? territory-rights { film-id: film-id, territory: territory }))
      )
    (begin
      (map-set territory-rights
        { film-id: film-id, territory: territory }
        {
          licensee: licensee,
          license-fee: fee,
          revenue-share: revenue-share,
          start-date: stacks-block-height,
          end-date: (+ stacks-block-height duration),
          exclusive: exclusive
        }
      )
      (ok true)
    )
    (if (is-none (map-get? film-catalog { film-id: film-id }))
      err-not-found
      err-territory-conflict
    )
  )
)

(define-public (create-marketing-campaign (film-id uint) (territory (string-ascii 50)) (budget uint))
  (let ((campaign-id (var-get next-campaign-id)))
    (if (is-some (map-get? film-catalog { film-id: film-id }))
      (begin
        (map-set marketing-campaigns
          { campaign-id: campaign-id }
          {
            film-id: film-id,
            territory: territory,
            budget: budget,
            spend: u0,
            manager: tx-sender,
            active: true
          }
        )
        (var-set next-campaign-id (+ campaign-id u1))
        (ok campaign-id)
      )
      err-not-found
    )
  )
)

(define-public (record-revenue (film-id uint) (territory (string-ascii 50)) (period uint) (box-office uint) (streaming uint) (other uint))
  (match (map-get? film-catalog { film-id: film-id })
    film (let ((total-new-revenue (+ box-office (+ streaming other))))
      (begin
        (map-set revenue-collections
          { film-id: film-id, territory: territory, period: period }
          {
            box-office: box-office,
            streaming: streaming,
            other: other,
            collected-at: stacks-block-height
          }
        )
        (map-set film-catalog
          { film-id: film-id }
          (merge film { total-revenue: (+ (get total-revenue film) total-new-revenue) })
        )
        (ok true)
      )
    )
    err-not-found
  )
)

(define-public (update-campaign-spend (campaign-id uint) (amount uint))
  (match (map-get? marketing-campaigns { campaign-id: campaign-id })
    campaign (if (is-eq tx-sender (get manager campaign))
      (begin
        (map-set marketing-campaigns
          { campaign-id: campaign-id }
          (merge campaign { spend: (+ (get spend campaign) amount) })
        )
        (ok true)
      )
      err-unauthorized
    )
    err-not-found
  )
)

(define-read-only (get-film-info (film-id uint))
  (map-get? film-catalog { film-id: film-id })
)

(define-read-only (get-territory-rights (film-id uint) (territory (string-ascii 50)))
  (map-get? territory-rights { film-id: film-id, territory: territory })
)

(define-read-only (get-campaign-details (campaign-id uint))
  (map-get? marketing-campaigns { campaign-id: campaign-id })
)

(define-read-only (get-revenue-data (film-id uint) (territory (string-ascii 50)) (period uint))
  (map-get? revenue-collections { film-id: film-id, territory: territory, period: period })
)


;; title: distribution-platform
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

