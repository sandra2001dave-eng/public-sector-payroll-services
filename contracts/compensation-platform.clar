;; Public Sector Payroll Compensation Platform

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-already-processed (err u103))

(define-map employees
    { employee-id: uint }
    {
        name: (string-ascii 100),
        department: (string-ascii 100),
        base-salary: uint,
        pay-grade: (string-ascii 20),
        active: bool
    }
)

(define-map time-records
    { record-id: uint }
    {
        employee-id: uint,
        pay-period: (string-ascii 30),
        hours-worked: uint,
        overtime-hours: uint,
        submitted-date: uint
    }
)

(define-map payroll-runs
    { payroll-id: uint }
    {
        employee-id: uint,
        gross-pay: uint,
        benefit-deductions: uint,
        tax-withholding: uint,
        net-pay: uint,
        pay-period: (string-ascii 30),
        processed: bool,
        process-date: uint
    }
)

(define-data-var employee-nonce uint u0)
(define-data-var record-nonce uint u0)
(define-data-var payroll-nonce uint u0)

(define-read-only (get-employee (employee-id uint))
    (map-get? employees { employee-id: employee-id })
)

(define-read-only (get-time-record (record-id uint))
    (map-get? time-records { record-id: record-id })
)

(define-read-only (get-payroll (payroll-id uint))
    (map-get? payroll-runs { payroll-id: payroll-id })
)

(define-public (register-employee (name (string-ascii 100)) (department (string-ascii 100)) (base-salary uint) (pay-grade (string-ascii 20)))
    (let
        (
            (new-employee-id (+ (var-get employee-nonce) u1))
        )
        (asserts! (is-eq contract-owner tx-sender) err-owner-only)
        (asserts! (> base-salary u0) err-invalid-amount)
        (map-set employees
            { employee-id: new-employee-id }
            {
                name: name,
                department: department,
                base-salary: base-salary,
                pay-grade: pay-grade,
                active: true
            }
        )
        (var-set employee-nonce new-employee-id)
        (ok new-employee-id)
    )
)

(define-public (submit-time (employee-id uint) (pay-period (string-ascii 30)) (hours-worked uint) (overtime-hours uint))
    (let
        (
            (employee (unwrap! (map-get? employees { employee-id: employee-id }) err-not-found))
            (new-record-id (+ (var-get record-nonce) u1))
        )
        (map-set time-records
            { record-id: new-record-id }
            {
                employee-id: employee-id,
                pay-period: pay-period,
                hours-worked: hours-worked,
                overtime-hours: overtime-hours,
                submitted-date: stacks-block-height
            }
        )
        (var-set record-nonce new-record-id)
        (ok new-record-id)
    )
)

(define-public (process-payroll (employee-id uint) (gross-pay uint) (benefit-deductions uint) (tax-withholding uint) (pay-period (string-ascii 30)))
    (let
        (
            (employee (unwrap! (map-get? employees { employee-id: employee-id }) err-not-found))
            (new-payroll-id (+ (var-get payroll-nonce) u1))
            (net-pay (- (- gross-pay benefit-deductions) tax-withholding))
        )
        (asserts! (is-eq contract-owner tx-sender) err-owner-only)
        (asserts! (> gross-pay u0) err-invalid-amount)
        (map-set payroll-runs
            { payroll-id: new-payroll-id }
            {
                employee-id: employee-id,
                gross-pay: gross-pay,
                benefit-deductions: benefit-deductions,
                tax-withholding: tax-withholding,
                net-pay: net-pay,
                pay-period: pay-period,
                processed: false,
                process-date: stacks-block-height
            }
        )
        (var-set payroll-nonce new-payroll-id)
        (ok new-payroll-id)
    )
)

(define-public (finalize-payroll (payroll-id uint))
    (let
        (
            (payroll (unwrap! (map-get? payroll-runs { payroll-id: payroll-id }) err-not-found))
        )
        (asserts! (is-eq contract-owner tx-sender) err-owner-only)
        (asserts! (not (get processed payroll)) err-already-processed)
        (map-set payroll-runs
            { payroll-id: payroll-id }
            (merge payroll { processed: true })
        )
        (ok true)
    )
)

(define-public (update-employee-status (employee-id uint) (active bool))
    (let
        (
            (employee (unwrap! (map-get? employees { employee-id: employee-id }) err-not-found))
        )
        (asserts! (is-eq contract-owner tx-sender) err-owner-only)
        (map-set employees
            { employee-id: employee-id }
            (merge employee { active: active })
        )
        (ok true)
    )
)


;; title: compensation-platform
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

