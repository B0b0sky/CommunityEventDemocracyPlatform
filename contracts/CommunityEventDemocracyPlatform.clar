;; Community Event Democracy Platform
;; Democratic community event planning system

;; Define data structures
(define-map event-proposals uint {
    organizer: principal,
    event-name: (string-ascii 200),
    event-description: (string-ascii 800),
    proposed-date: (string-ascii 50),
    community-support: uint,
    community-opposition: uint,
    is-active: bool
})

(define-map community-votes {member: principal, proposal-id: uint} bool)
(define-data-var next-proposal-id uint u1)

;; Propose an event
(define-public (propose-event (event-name (string-ascii 200)) (event-description (string-ascii 800)) (proposed-date (string-ascii 50)))
    (let ((proposal-id (var-get next-proposal-id)))
        (map-set event-proposals proposal-id {
            organizer: tx-sender,
            event-name: event-name,
            event-description: event-description,
            proposed-date: proposed-date,
            community-support: u0,
            community-opposition: u0,
            is-active: true
        })
        (var-set next-proposal-id (+ proposal-id u1))
        (ok proposal-id)
    )
)

;; Vote on event proposal
(define-public (vote-on-event (proposal-id uint) (support bool))
    (let ((proposal (unwrap! (map-get? event-proposals proposal-id) (err u404)))
          (vote-key {member: tx-sender, proposal-id: proposal-id}))
        (asserts! (get is-active proposal) (err u400))
        (asserts! (is-none (map-get? community-votes vote-key)) (err u403))
        
        (map-set community-votes vote-key true)
        (if support
            (map-set event-proposals proposal-id (merge proposal {community-support: (+ (get community-support proposal) u1)}))
            (map-set event-proposals proposal-id (merge proposal {community-opposition: (+ (get community-opposition proposal) u1)}))
        )
        (ok true)
    )
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? event-proposals proposal-id)
)

;; Get community sentiment
(define-read-only (get-community-sentiment (proposal-id uint))
    (match (map-get? event-proposals proposal-id)
        proposal (ok {support: (get community-support proposal), opposition: (get community-opposition proposal)})
        (err u404)
    )
)
