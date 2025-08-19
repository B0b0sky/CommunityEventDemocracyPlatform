# Community Event Democracy Platform

A decentralized smart contract system for democratic community event planning and decision-making.

## Overview

The Event Democracy platform empowers communities to propose and collectively decide on events through transparent voting. Community members can propose events and support their preferred choices, ensuring democratic participation in event planning.

## Features

- **Event Proposals**: Community members can propose new events
- **Democratic Support**: Members can support one event proposal per planning cycle
- **Transparent Process**: All proposals and support decisions are recorded on-chain
- **Community Engagement**: Facilitates inclusive community event planning

## Smart Contract Functions

### Public Functions
- `propose-event()` - Propose a new community event
- `support-event(event-id)` - Support a specific event proposal

### Read-Only Functions
- `get-event-support(event-id)` - Get total support count for an event
- `has-supported(member)` - Check if member has supported any event
- `get-proposed-events()` - Get total number of proposed events

## Usage

Deploy the contract to enable democratic community event planning where all members can participate in proposing and selecting events for their community.
\`\`\`

```clarity file="project-4-skill-exchange/contracts/skill-marketplace.clar"
;; SkillMarketplace: A decentralized platform for skill exchange opportunity voting
;; Core Data Structures
(define-map skill-seekers principal uint)    ;; Tracks seekers and their preferred exchanges
(define-map exchange-opportunities uint uint) ;; Tracks opportunities and their interest counts
(define-data-var opportunity-counter uint u0) ;; Keeps count of total posted opportunities

;; Public function to post a new skill exchange opportunity
(define-public (post-opportunity)
  (let ((opportunity-id (+ (var-get opportunity-counter) u1)))
    (map-set exchange-opportunities opportunity-id u0) ;; Initialize interest for the new opportunity to 0
    (var-set opportunity-counter opportunity-id)       ;; Increment opportunity-counter
    (ok opportunity-id)
  )
)

;; Public function to express interest in a skill exchange
(define-public (express-interest (opportunity-id uint))
  (let ((seeker tx-sender))
    (if (is-some (map-get? skill-seekers seeker))
        (err u6000)  ;; Error: Seeker has already expressed interest in an opportunity
        (if (is-none (map-get? exchange-opportunities opportunity-id))
            (err u6001)  ;; Error: Skill exchange opportunity does not exist
            (begin
              ;; Register the seeker's interest
              (map-set skill-seekers seeker opportunity-id)
              ;; Increment the opportunity's interest count
              (map-set exchange-opportunities opportunity-id (+ (default-to u0 (map-get? exchange-opportunities opportunity-id)) u1))
              (ok opportunity-id)
            )
        )
    )
  )
)

;; Read-only function to get total interest for an opportunity
(define-read-only (get-interest-level (opportunity-id uint))
  (default-to u0 (map-get? exchange-opportunities opportunity-id))
)

;; Read-only function to check if a seeker has expressed interest
(define-read-only (has-expressed-interest (seeker principal))
  (is-some (map-get? skill-seekers seeker))
)

;; Read-only function to get the total number of opportunities
(define-read-only (get-total-opportunities)
  (var-get opportunity-counter)
)

;; Read-only function to compare interest levels
(define-read-only (higher-interest (interest-a uint) (interest-b uint))
  (if (>= interest-a interest-b)
      interest-a
      interest-b
  )
)
