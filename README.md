# Public Sector Payroll Services

This project implements a comprehensive payroll processing system designed for public sector organizations. The contract handles employee registration, time tracking, benefit deductions, tax withholding calculations, and payroll finalization—covering the complete compensation workflow for government employees.

## How It Works

Employees get registered with their department, base salary, and pay grade. Time records track regular and overtime hours for each pay period. When processing payroll, the system calculates net pay by deducting benefits and tax withholding from gross pay. Payroll runs can be created and then finalized once verified, with a safeguard against double-processing the same pay period.

## Key Components

- **Employee Management**: Register and track government employees with salary and department info
- **Time Tracking**: Submit hours worked and overtime for accurate pay calculations  
- **Deduction Processing**: Handle benefit deductions and tax withholding automatically
- **Payroll Finalization**: Two-step process ensures payroll gets reviewed before marking complete
- **Status Controls**: Activate or deactivate employees as needed

The system uses three separate maps for employees, time records, and payroll runs, keeping compensation data organized and audit-ready.
