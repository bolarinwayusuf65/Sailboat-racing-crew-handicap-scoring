;; Sailboat Race Scorer Smart Contract
;; Manages race results, handicap calculations, corrected times, series standings, and awards

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-status (err u105))

;; Data Variables
(define-data-var regatta-counter uint u0)
(define-data-var race-counter uint u0)
(define-data-var boat-counter uint u0)
(define-data-var result-counter uint u0)

;; Regatta Series
(define-map regattas
    { regatta-id: uint }
    {
        organizer: principal,
        regatta-name: (string-ascii 100),
        start-date: uint,
        end-date: uint,
        race-count: uint,
        scoring-system: (string-ascii 30),
        discard-count: uint,
        status: (string-ascii 20)
    }
)

;; Race Events
(define-map races
    { race-id: uint }
    {
        regatta-id: uint,
        race-number: uint,
        race-date: uint,
        course-distance: uint,
        wind-speed: uint,
        wind-direction: (string-ascii 20),
        race-officer: principal,
        status: (string-ascii 20),
        participants: uint
    }
)

;; Boat Registry
(define-map boats
    { boat-id: uint }
    {
        owner: principal,
        boat-name: (string-ascii 50),
        sail-number: (string-ascii 20),
        boat-class: (string-ascii 30),
        handicap-rating: uint,
        handicap-system: (string-ascii 20),
        registered-at: uint
    }
)

;; Race Results
(define-map race-results
    { result-id: uint }
    {
        race-id: uint,
        boat-id: uint,
        finish-time: uint,
        elapsed-time: uint,
        corrected-time: uint,
        finish-position: uint,
        corrected-position: uint,
        points: uint,
        race-code: (string-ascii 10),
        protest-filed: bool
    }
)

;; Series Standings
(define-map series-standings
    { regatta-id: uint, boat-id: uint }
    {
        total-races: uint,
        total-points: uint,
        net-points: uint,
        best-finish: uint,
        discards-applied: uint,
        series-position: uint
    }
)

;; Awards
(define-map awards
    { regatta-id: uint, award-type: (string-ascii 50) }
    {
        boat-id: uint,
        recipient: principal,
        award-name: (string-ascii 100),
        awarded-date: uint
    }
)

;; Race Committee Permissions
(define-map race-officials
    { regatta-id: uint, official: principal }
    { can-score: bool, can-edit: bool, role: (string-ascii 30) }
)

;; Read-only functions

(define-read-only (get-regatta (regatta-id uint))
    (ok (map-get? regattas { regatta-id: regatta-id }))
)

(define-read-only (get-race (race-id uint))
    (ok (map-get? races { race-id: race-id }))
)

(define-read-only (get-boat (boat-id uint))
    (ok (map-get? boats { boat-id: boat-id }))
)

(define-read-only (get-race-result (result-id uint))
    (ok (map-get? race-results { result-id: result-id }))
)

(define-read-only (get-series-standing (regatta-id uint) (boat-id uint))
    (ok (map-get? series-standings { regatta-id: regatta-id, boat-id: boat-id }))
)

(define-read-only (get-award (regatta-id uint) (award-type (string-ascii 50)))
    (ok (map-get? awards { regatta-id: regatta-id, award-type: award-type }))
)

(define-read-only (check-official-permission (regatta-id uint) (official principal))
    (ok (map-get? race-officials { regatta-id: regatta-id, official: official }))
)

(define-read-only (get-regatta-counter)
    (ok (var-get regatta-counter))
)

(define-read-only (get-race-counter)
    (ok (var-get race-counter))
)

(define-read-only (get-boat-counter)
    (ok (var-get boat-counter))
)

;; Private functions

(define-private (has-scoring-permission (regatta-id uint) (user principal))
    (let ((regatta (unwrap! (map-get? regattas { regatta-id: regatta-id }) false)))
        (or
            (is-eq user (get organizer regatta))
            (is-eq user contract-owner)
            (match (map-get? race-officials { regatta-id: regatta-id, official: user })
                perm (get can-score perm)
                false
            )
        )
    )
)

(define-private (calculate-corrected-time (elapsed-time uint) (handicap-rating uint))
    (if (> handicap-rating u0)
        (/ (* elapsed-time u1000) handicap-rating)
        elapsed-time
    )
)

;; Public functions

;; Create regatta series
(define-public (create-regatta
    (regatta-name (string-ascii 100))
    (start-date uint)
    (end-date uint)
    (scoring-system (string-ascii 30))
    (discard-count uint))
    (let
        (
            (new-regatta-id (+ (var-get regatta-counter) u1))
        )
        (asserts! (< start-date end-date) err-invalid-input)
        
        (map-set regattas
            { regatta-id: new-regatta-id }
            {
                organizer: tx-sender,
                regatta-name: regatta-name,
                start-date: start-date,
                end-date: end-date,
                race-count: u0,
                scoring-system: scoring-system,
                discard-count: discard-count,
                status: "scheduled"
            }
        )
        
        (var-set regatta-counter new-regatta-id)
        (ok new-regatta-id)
    )
)

;; Register boat
(define-public (register-boat
    (boat-name (string-ascii 50))
    (sail-number (string-ascii 20))
    (boat-class (string-ascii 30))
    (handicap-rating uint)
    (handicap-system (string-ascii 20)))
    (let
        (
            (new-boat-id (+ (var-get boat-counter) u1))
        )
        (asserts! (> handicap-rating u0) err-invalid-input)
        
        (map-set boats
            { boat-id: new-boat-id }
            {
                owner: tx-sender,
                boat-name: boat-name,
                sail-number: sail-number,
                boat-class: boat-class,
                handicap-rating: handicap-rating,
                handicap-system: handicap-system,
                registered-at: block-height
            }
        )
        
        (var-set boat-counter new-boat-id)
        (ok new-boat-id)
    )
)

;; Create race event
(define-public (create-race
    (regatta-id uint)
    (race-number uint)
    (race-date uint)
    (course-distance uint)
    (wind-speed uint)
    (wind-direction (string-ascii 20)))
    (let
        (
            (new-race-id (+ (var-get race-counter) u1))
            (regatta (unwrap! (map-get? regattas { regatta-id: regatta-id }) err-not-found))
            (new-race-count (+ (get race-count regatta) u1))
        )
        (asserts! (has-scoring-permission regatta-id tx-sender) err-unauthorized)
        
        (map-set races
            { race-id: new-race-id }
            {
                regatta-id: regatta-id,
                race-number: race-number,
                race-date: race-date,
                course-distance: course-distance,
                wind-speed: wind-speed,
                wind-direction: wind-direction,
                race-officer: tx-sender,
                status: "scheduled",
                participants: u0
            }
        )
        
        (map-set regattas
            { regatta-id: regatta-id }
            (merge regatta { race-count: new-race-count })
        )
        
        (var-set race-counter new-race-id)
        (ok new-race-id)
    )
)

;; Record race finish
(define-public (record-finish
    (race-id uint)
    (boat-id uint)
    (finish-time uint)
    (elapsed-time uint)
    (finish-position uint)
    (race-code (string-ascii 10)))
    (let
        (
            (new-result-id (+ (var-get result-counter) u1))
            (race (unwrap! (map-get? races { race-id: race-id }) err-not-found))
            (boat (unwrap! (map-get? boats { boat-id: boat-id }) err-not-found))
            (regatta-id (get regatta-id race))
            (corrected (calculate-corrected-time elapsed-time (get handicap-rating boat)))
            (base-points (+ finish-position u1))
        )
        (asserts! (has-scoring-permission regatta-id tx-sender) err-unauthorized)
        
        (map-set race-results
            { result-id: new-result-id }
            {
                race-id: race-id,
                boat-id: boat-id,
                finish-time: finish-time,
                elapsed-time: elapsed-time,
                corrected-time: corrected,
                finish-position: finish-position,
                corrected-position: u0,
                points: base-points,
                race-code: race-code,
                protest-filed: false
            }
        )
        
        (var-set result-counter new-result-id)
        (unwrap! (update-series-standings regatta-id boat-id base-points) err-invalid-input)
        (ok new-result-id)
    )
)

;; Update corrected position and points
(define-public (update-corrected-result
    (result-id uint)
    (corrected-position uint)
    (corrected-points uint))
    (let
        (
            (result (unwrap! (map-get? race-results { result-id: result-id }) err-not-found))
            (race (unwrap! (map-get? races { race-id: (get race-id result) }) err-not-found))
            (regatta-id (get regatta-id race))
        )
        (asserts! (has-scoring-permission regatta-id tx-sender) err-unauthorized)
        
        (map-set race-results
            { result-id: result-id }
            (merge result {
                corrected-position: corrected-position,
                points: corrected-points
            })
        )
        (ok true)
    )
)

;; Update series standings
(define-private (update-series-standings (regatta-id uint) (boat-id uint) (points uint))
    (let
        (
            (current-standing (default-to
                { total-races: u0, total-points: u0, net-points: u0, best-finish: u999, discards-applied: u0, series-position: u0 }
                (map-get? series-standings { regatta-id: regatta-id, boat-id: boat-id })
            ))
            (new-total-races (+ (get total-races current-standing) u1))
            (new-total-points (+ (get total-points current-standing) points))
            (new-best (if (< points (get best-finish current-standing)) points (get best-finish current-standing)))
        )
        
        (map-set series-standings
            { regatta-id: regatta-id, boat-id: boat-id }
            {
                total-races: new-total-races,
                total-points: new-total-points,
                net-points: new-total-points,
                best-finish: new-best,
                discards-applied: (get discards-applied current-standing),
                series-position: u0
            }
        )
        (ok true)
    )
)

;; Apply discard races
(define-public (apply-discards (regatta-id uint) (boat-id uint) (discard-points uint))
    (let
        (
            (regatta (unwrap! (map-get? regattas { regatta-id: regatta-id }) err-not-found))
            (standing (unwrap! (map-get? series-standings { regatta-id: regatta-id, boat-id: boat-id }) err-not-found))
            (new-net-points (- (get total-points standing) discard-points))
        )
        (asserts! (has-scoring-permission regatta-id tx-sender) err-unauthorized)
        
        (map-set series-standings
            { regatta-id: regatta-id, boat-id: boat-id }
            (merge standing {
                net-points: new-net-points,
                discards-applied: (+ (get discards-applied standing) u1)
            })
        )
        (ok true)
    )
)

;; Award trophy
(define-public (award-trophy
    (regatta-id uint)
    (boat-id uint)
    (award-type (string-ascii 50))
    (award-name (string-ascii 100)))
    (let
        (
            (regatta (unwrap! (map-get? regattas { regatta-id: regatta-id }) err-not-found))
            (boat (unwrap! (map-get? boats { boat-id: boat-id }) err-not-found))
        )
        (asserts! (has-scoring-permission regatta-id tx-sender) err-unauthorized)
        
        (map-set awards
            { regatta-id: regatta-id, award-type: award-type }
            {
                boat-id: boat-id,
                recipient: (get owner boat),
                award-name: award-name,
                awarded-date: block-height
            }
        )
        (ok true)
    )
)

;; Grant race official permission
(define-public (grant-official-permission
    (regatta-id uint)
    (official principal)
    (can-score bool)
    (can-edit bool)
    (role (string-ascii 30)))
    (let
        (
            (regatta (unwrap! (map-get? regattas { regatta-id: regatta-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get organizer regatta)) err-unauthorized)
        
        (map-set race-officials
            { regatta-id: regatta-id, official: official }
            { can-score: can-score, can-edit: can-edit, role: role }
        )
        (ok true)
    )
)

;; File protest
(define-public (file-protest (result-id uint))
    (let
        (
            (result (unwrap! (map-get? race-results { result-id: result-id }) err-not-found))
            (race (unwrap! (map-get? races { race-id: (get race-id result) }) err-not-found))
            (regatta-id (get regatta-id race))
        )
        (asserts! (has-scoring-permission regatta-id tx-sender) err-unauthorized)
        
        (map-set race-results
            { result-id: result-id }
            (merge result { protest-filed: true })
        )
        (ok true)
    )
)

;; Complete regatta
(define-public (complete-regatta (regatta-id uint))
    (let
        (
            (regatta (unwrap! (map-get? regattas { regatta-id: regatta-id }) err-not-found))
        )
        (asserts! (has-scoring-permission regatta-id tx-sender) err-unauthorized)
        
        (map-set regattas
            { regatta-id: regatta-id }
            (merge regatta { status: "completed" })
        )
        (ok true)
    )
)

