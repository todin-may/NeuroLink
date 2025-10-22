
;; title: NeuroLink
;; version: 1.0.0
;; summary: Neurotech index tracking system for brain-machine interfaces, neural implants, and cognitive enhancement research
;; description: A comprehensive smart contract for managing and tracking neurotech research projects, including BMI devices, neural implants, and cognitive enhancement studies

;; traits
;;

;; token definitions
;;

;; constants
;;

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROJECT-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-PARAMS (err u103))
(define-constant ERR-NOT-OWNER (err u104))
(define-constant ERR-INVALID-STATUS (err u105))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Project categories
(define-constant CATEGORY-BMI u1)  ;; Brain-Machine Interface
(define-constant CATEGORY-NEURAL-IMPLANT u2)  ;; Neural Implants
(define-constant CATEGORY-COGNITIVE-ENHANCEMENT u3)  ;; Cognitive Enhancement

;; Project status
(define-constant STATUS-PROPOSED u1)
(define-constant STATUS-IN-PROGRESS u2)
(define-constant STATUS-COMPLETED u3)
(define-constant STATUS-PAUSED u4)
(define-constant STATUS-CANCELLED u5)

;; data vars
;;

;; Counter for project IDs
(define-data-var project-counter uint u0)

;; Total projects by category
(define-data-var total-bmi-projects uint u0)
(define-data-var total-neural-implant-projects uint u0)
(define-data-var total-cognitive-enhancement-projects uint u0)

;; data maps
;;

;; Main project data structure
(define-map projects
    { project-id: uint }
    {
        name: (string-ascii 100),
        description: (string-utf8 500),
        category: uint,
        status: uint,
        researcher: principal,
        funding-amount: uint,
        start-block: uint,
        completion-block: (optional uint),
        participants-count: uint,
        success-rate: uint,  ;; Percentage (0-100)
        active: bool
    }
)

;; Project milestones
(define-map project-milestones
    { project-id: uint, milestone-id: uint }
    {
        title: (string-ascii 100),
        description: (string-utf8 300),
        completed: bool,
        completion-block: (optional uint)
    }
)

;; Milestone counter per project
(define-map milestone-counters
    { project-id: uint }
    { count: uint }
)

;; Researcher records
(define-map researchers
    { researcher: principal }
    {
        total-projects: uint,
        active-projects: uint,
        completed-projects: uint,
        total-funding: uint
    }
)

;; Project funding contributions
(define-map project-funding
    { project-id: uint, contributor: principal }
    { amount: uint }
)

;; Index metrics for overall tracking
(define-map category-metrics
    { category: uint }
    {
        total-projects: uint,
        active-projects: uint,
        completed-projects: uint,
        total-funding: uint,
        average-success-rate: uint
    }
)

;; public functions
;;

;; Register a new neurotech research project
(define-public (register-project
    (name (string-ascii 100))
    (description (string-utf8 500))
    (category uint)
    (funding-amount uint)
    (participants-count uint))
    (let
        (
            (new-project-id (+ (var-get project-counter) u1))
            (researcher tx-sender)
        )
        ;; Validate category
        (asserts! (or (is-eq category CATEGORY-BMI)
                     (is-eq category CATEGORY-NEURAL-IMPLANT)
                     (is-eq category CATEGORY-COGNITIVE-ENHANCEMENT))
                 ERR-INVALID-PARAMS)

        ;; Validate funding amount
        (asserts! (> funding-amount u0) ERR-INVALID-PARAMS)

        ;; Create project
        (map-set projects
            { project-id: new-project-id }
            {
                name: name,
                description: description,
                category: category,
                status: STATUS-PROPOSED,
                researcher: researcher,
                funding-amount: funding-amount,
                start-block: block-height,
                completion-block: none,
                participants-count: participants-count,
                success-rate: u0,
                active: true
            }
        )

        ;; Initialize milestone counter
        (map-set milestone-counters
            { project-id: new-project-id }
            { count: u0 }
        )

        ;; Update researcher stats
        (update-researcher-stats researcher true false)

        ;; Update category metrics
        (update-category-metrics category true false funding-amount)

        ;; Increment counters
        (var-set project-counter new-project-id)

        ;; Increment category-specific counter
        (if (is-eq category CATEGORY-BMI)
            (var-set total-bmi-projects (+ (var-get total-bmi-projects) u1))
            (if (is-eq category CATEGORY-NEURAL-IMPLANT)
                (var-set total-neural-implant-projects (+ (var-get total-neural-implant-projects) u1))
                (var-set total-cognitive-enhancement-projects (+ (var-get total-cognitive-enhancement-projects) u1))
            )
        )

        (ok new-project-id)
    )
)

;; Update project status
(define-public (update-project-status (project-id uint) (new-status uint))
    (let
        (
            (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        )
        ;; Verify caller is the researcher
        (asserts! (is-eq tx-sender (get researcher project)) ERR-NOT-AUTHORIZED)

        ;; Validate status
        (asserts! (or (is-eq new-status STATUS-PROPOSED)
                     (is-eq new-status STATUS-IN-PROGRESS)
                     (is-eq new-status STATUS-COMPLETED)
                     (is-eq new-status STATUS-PAUSED)
                     (is-eq new-status STATUS-CANCELLED))
                 ERR-INVALID-STATUS)

        ;; Update project
        (map-set projects
            { project-id: project-id }
            (merge project {
                status: new-status,
                completion-block: (if (is-eq new-status STATUS-COMPLETED)
                    (some block-height)
                    (get completion-block project))
            })
        )

        ;; Update researcher stats if completed
        (if (is-eq new-status STATUS-COMPLETED)
            (begin
                (update-researcher-stats (get researcher project) false true)
                (ok true)
            )
            (ok true)
        )
    )
)

;; Add milestone to a project
(define-public (add-milestone
    (project-id uint)
    (title (string-ascii 100))
    (description (string-utf8 300)))
    (let
        (
            (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
            (counter-data (unwrap! (map-get? milestone-counters { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
            (new-milestone-id (+ (get count counter-data) u1))
        )
        ;; Verify caller is the researcher
        (asserts! (is-eq tx-sender (get researcher project)) ERR-NOT-AUTHORIZED)

        ;; Add milestone
        (map-set project-milestones
            { project-id: project-id, milestone-id: new-milestone-id }
            {
                title: title,
                description: description,
                completed: false,
                completion-block: none
            }
        )

        ;; Update counter
        (map-set milestone-counters
            { project-id: project-id }
            { count: new-milestone-id }
        )

        (ok new-milestone-id)
    )
)

;; Complete a milestone
(define-public (complete-milestone (project-id uint) (milestone-id uint))
    (let
        (
            (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
            (milestone (unwrap! (map-get? project-milestones
                { project-id: project-id, milestone-id: milestone-id })
                ERR-PROJECT-NOT-FOUND))
        )
        ;; Verify caller is the researcher
        (asserts! (is-eq tx-sender (get researcher project)) ERR-NOT-AUTHORIZED)

        ;; Mark milestone as completed
        (map-set project-milestones
            { project-id: project-id, milestone-id: milestone-id }
            (merge milestone {
                completed: true,
                completion-block: (some block-height)
            })
        )

        (ok true)
    )
)

;; Update project success rate
(define-public (update-success-rate (project-id uint) (success-rate uint))
    (let
        (
            (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        )
        ;; Verify caller is the researcher
        (asserts! (is-eq tx-sender (get researcher project)) ERR-NOT-AUTHORIZED)

        ;; Validate success rate (0-100)
        (asserts! (<= success-rate u100) ERR-INVALID-PARAMS)

        ;; Update project
        (map-set projects
            { project-id: project-id }
            (merge project { success-rate: success-rate })
        )

        (ok true)
    )
)

;; Contribute funding to a project
(define-public (contribute-funding (project-id uint) (amount uint))
    (let
        (
            (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
            (contributor tx-sender)
            (current-contribution (default-to u0
                (get amount (map-get? project-funding
                    { project-id: project-id, contributor: contributor }))))
        )
        ;; Validate amount
        (asserts! (> amount u0) ERR-INVALID-PARAMS)

        ;; Update contribution record
        (map-set project-funding
            { project-id: project-id, contributor: contributor }
            { amount: (+ current-contribution amount) }
        )

        ;; Update project funding amount
        (map-set projects
            { project-id: project-id }
            (merge project {
                funding-amount: (+ (get funding-amount project) amount)
            })
        )

        (ok true)
    )
)

;; Deactivate a project (only contract owner)
(define-public (deactivate-project (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        )
        ;; Only contract owner can deactivate
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

        ;; Deactivate project
        (map-set projects
            { project-id: project-id }
            (merge project { active: false })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get project details
(define-read-only (get-project (project-id uint))
    (ok (map-get? projects { project-id: project-id }))
)

;; Get milestone details
(define-read-only (get-milestone (project-id uint) (milestone-id uint))
    (ok (map-get? project-milestones { project-id: project-id, milestone-id: milestone-id }))
)

;; Get researcher stats
(define-read-only (get-researcher-stats (researcher principal))
    (ok (map-get? researchers { researcher: researcher }))
)

;; Get category metrics
(define-read-only (get-category-metrics (category uint))
    (ok (map-get? category-metrics { category: category }))
)

;; Get total project count
(define-read-only (get-total-projects)
    (ok (var-get project-counter))
)

;; Get category-specific project counts
(define-read-only (get-bmi-projects-count)
    (ok (var-get total-bmi-projects))
)

(define-read-only (get-neural-implant-projects-count)
    (ok (var-get total-neural-implant-projects))
)

(define-read-only (get-cognitive-enhancement-projects-count)
    (ok (var-get total-cognitive-enhancement-projects))
)

;; Get project funding contribution
(define-read-only (get-funding-contribution (project-id uint) (contributor principal))
    (ok (map-get? project-funding { project-id: project-id, contributor: contributor }))
)

;; Get milestone count for a project
(define-read-only (get-milestone-count (project-id uint))
    (ok (map-get? milestone-counters { project-id: project-id }))
)

;; Check if project is active
(define-read-only (is-project-active (project-id uint))
    (ok (match (map-get? projects { project-id: project-id })
        project (get active project)
        false))
)

;; private functions
;;

;; Update researcher statistics
(define-private (update-researcher-stats
    (researcher principal)
    (is-new bool)
    (is-completed bool))
    (let
        (
            (current-stats (default-to
                { total-projects: u0, active-projects: u0, completed-projects: u0, total-funding: u0 }
                (map-get? researchers { researcher: researcher })))
        )
        (map-set researchers
            { researcher: researcher }
            {
                total-projects: (if is-new
                    (+ (get total-projects current-stats) u1)
                    (get total-projects current-stats)),
                active-projects: (if is-new
                    (+ (get active-projects current-stats) u1)
                    (if is-completed
                        (- (get active-projects current-stats) u1)
                        (get active-projects current-stats))),
                completed-projects: (if is-completed
                    (+ (get completed-projects current-stats) u1)
                    (get completed-projects current-stats)),
                total-funding: (get total-funding current-stats)
            }
        )
        true
    )
)

;; Update category metrics
(define-private (update-category-metrics
    (category uint)
    (is-new bool)
    (is-completed bool)
    (funding uint))
    (let
        (
            (current-metrics (default-to
                { total-projects: u0, active-projects: u0, completed-projects: u0,
                  total-funding: u0, average-success-rate: u0 }
                (map-get? category-metrics { category: category })))
        )
        (map-set category-metrics
            { category: category }
            {
                total-projects: (if is-new
                    (+ (get total-projects current-metrics) u1)
                    (get total-projects current-metrics)),
                active-projects: (if is-new
                    (+ (get active-projects current-metrics) u1)
                    (if is-completed
                        (- (get active-projects current-metrics) u1)
                        (get active-projects current-metrics))),
                completed-projects: (if is-completed
                    (+ (get completed-projects current-metrics) u1)
                    (get completed-projects current-metrics)),
                total-funding: (+ (get total-funding current-metrics) funding),
                average-success-rate: (get average-success-rate current-metrics)
            }
        )
        true
    )
)
