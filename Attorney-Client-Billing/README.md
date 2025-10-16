# Legal Practice Management & Automated Billing Platform

A comprehensive blockchain-based smart contract system for managing legal practice operations, built on the Stacks blockchain using Clarity.

## Overview

This smart contract provides a complete solution for legal practice management including client management, attorney profiles, case tracking, automated time billing, invoice generation, payment processing with platform fees, and retainer account management. All transactions are transparent, immutable, and securely recorded on the blockchain.

## Features

### Core Functionality

- **Client Management**: Register and manage client accounts with activity tracking
- **Attorney Profiles**: Maintain attorney information including hourly rates and specializations
- **Case Management**: Create and track legal cases linking clients with attorneys
- **Time Tracking**: Record billable and non-billable work hours with automatic amount calculation
- **Invoice Generation**: Create invoices with customizable due dates
- **Payment Processing**: Process payments with automatic platform fee deduction
- **Retainer Accounts**: Establish and manage prepaid retainer balances

### Administrative Features

- Platform fee configuration (0-20%)
- Account activation/deactivation controls
- Emergency withdrawal capabilities
- Comprehensive system statistics

## Technical Specifications

### Billing Constants

- Minimum hourly rate: 50 STX
- Maximum hourly rate: 10,000 STX
- Minimum billable time: 1 minute
- Maximum daily time: 1,440 minutes (24 hours)
- Default platform fee: 5%
- Maximum platform fee: 20%

### Data Structures

#### Client
- Name (up to 100 characters)
- Principal address
- Active status
- Registration timestamp
- Account balance

#### Attorney
- Name (up to 100 characters)
- Principal address
- Hourly rate
- Specialization (up to 50 characters)
- Active status
- Registration timestamp
- Total earnings

#### Case
- Client ID
- Attorney ID
- Title (up to 200 characters)
- Description (up to 500 characters)
- Status (active, closed, pending)
- Creation and update timestamps
- Total billed amount

#### Time Entry
- Case ID
- Attorney ID
- Client ID
- Description (up to 500 characters)
- Minutes worked
- Rate used
- Amount calculated
- Recording timestamp
- Billable flag
- Invoiced status

#### Invoice
- Client ID
- Attorney ID
- Case ID
- Total amount
- Paid amount
- Status (pending, paid, overdue, cancelled)
- Due date
- Creation timestamp
- Payment timestamp (optional)

#### Payment
- Invoice ID
- Client ID
- Attorney ID
- Amount paid
- Platform fee deducted
- Attorney net amount
- Processing timestamp

#### Retainer Account
- Initial amount
- Current balance
- Active status
- Creation timestamp

## Public Functions

### Registration Functions

#### register-client
Register a new client account (owner only).

**Parameters:**
- `client-name`: string-ascii 100
- `client-addr`: principal

**Returns:** Client ID (uint)

#### register-attorney
Register a new attorney profile (owner only).

**Parameters:**
- `attorney-name`: string-ascii 100
- `attorney-addr`: principal
- `rate`: uint (hourly rate in STX)
- `spec`: string-ascii 50 (specialization)

**Returns:** Attorney ID (uint)

### Case Management

#### create-case
Create a new legal case (owner only).

**Parameters:**
- `client-id`: uint
- `attorney-id`: uint
- `case-title`: string-ascii 200
- `case-desc`: string-ascii 500

**Returns:** Case ID (uint)

#### update-case-status
Update case status (owner only).

**Parameters:**
- `case-id`: uint
- `new-status`: string-ascii 20 (active, closed, pending)

**Returns:** bool

#### add-to-case-total
Add amount to case total billing (owner only).

**Parameters:**
- `case-id`: uint
- `amount`: uint

**Returns:** bool

### Time Tracking

#### record-time
Record time entry for billable work (attorney or owner).

**Parameters:**
- `case-id`: uint
- `attorney-id`: uint
- `work-desc`: string-ascii 500
- `work-minutes`: uint
- `billable`: bool

**Returns:** Time entry ID (uint)

#### update-time-description
Update time entry description before invoicing (attorney or owner).

**Parameters:**
- `time-id`: uint
- `new-desc`: string-ascii 500

**Returns:** bool

#### mark-time-invoiced
Mark multiple time entries as invoiced (owner only).

**Parameters:**
- `time-ids`: list of up to 50 uint
- `invoice-id`: uint

**Returns:** bool

### Invoice Management

#### create-invoice
Generate invoice for services (owner only).

**Parameters:**
- `client-id`: uint
- `attorney-id`: uint
- `case-id`: uint
- `total`: uint
- `due-blocks`: uint (blocks until due)

**Returns:** Invoice ID (uint)

#### pay-invoice
Process invoice payment with platform fee (client only).

**Parameters:**
- `invoice-id`: uint
- `amount`: uint

**Returns:** bool

**Note:** Automatically deducts platform fee and transfers net amount to attorney.

#### mark-invoice-overdue
Mark invoice as overdue (owner only).

**Parameters:**
- `invoice-id`: uint

**Returns:** bool

#### cancel-invoice
Cancel pending invoice (owner only).

**Parameters:**
- `invoice-id`: uint

**Returns:** bool

### Retainer Management

#### create-retainer
Establish retainer account (client only).

**Parameters:**
- `client-id`: uint
- `attorney-id`: uint
- `amount`: uint

**Returns:** bool

**Note:** Transfers amount from client to contract custody.

#### add-to-retainer
Add funds to existing retainer (client only).

**Parameters:**
- `client-id`: uint
- `attorney-id`: uint
- `amount`: uint

**Returns:** bool

#### pay-from-retainer
Process payment from retainer balance (owner only).

**Parameters:**
- `client-id`: uint
- `attorney-id`: uint
- `amount`: uint

**Returns:** bool

#### close-retainer
Terminate retainer and refund balance (owner or client).

**Parameters:**
- `client-id`: uint
- `attorney-id`: uint

**Returns:** bool

### Attorney Functions

#### update-attorney-rate
Update attorney hourly rate (attorney or owner).

**Parameters:**
- `attorney-id`: uint
- `new-rate`: uint

**Returns:** bool

#### withdraw-earnings
Withdraw accumulated earnings (attorney only).

**Parameters:**
- `attorney-id`: uint
- `amount`: uint

**Returns:** bool

### Administrative Functions

#### set-platform-fee
Update platform fee percentage (owner only).

**Parameters:**
- `new-fee`: uint (0-20)

**Returns:** bool

#### disable-client
Deactivate client account (owner only).

**Parameters:**
- `client-id`: uint

**Returns:** bool

#### disable-attorney
Deactivate attorney account (owner only).

**Parameters:**
- `attorney-id`: uint

**Returns:** bool

#### emergency-withdraw
Emergency withdrawal of contract balance (owner only).

**Parameters:**
- `recipient`: principal

**Returns:** bool

## Read-Only Functions

### Data Retrieval

- `get-client`: Retrieve client information by ID
- `get-attorney`: Retrieve attorney information by ID
- `get-case`: Retrieve case information by ID
- `get-time-entry`: Retrieve time entry by ID
- `get-invoice`: Retrieve invoice by ID
- `get-payment`: Retrieve payment transaction by ID
- `get-retainer`: Retrieve retainer account details
- `get-stats`: Get comprehensive system statistics

### Status Checks

- `is-client-active`: Check if client is active
- `is-attorney-active`: Check if attorney is active
- `is-invoice-overdue`: Check if invoice is past due
- `get-platform-fee`: Get current platform fee percentage

### Calculations and Balances

- `calculate-bill-amount`: Calculate billable amount from minutes and rate
- `get-retainer-balance`: Get available retainer balance
- `get-attorney-total-earnings`: Get attorney's total earnings
- `get-time-entry-billing`: Get time entry billing status and amount

## Error Codes

### Authorization (100-199)
- 100: Unauthorized access
- 101: Not contract owner

### Entity Lookup (200-299)
- 200: Client not found
- 201: Client already exists
- 202: Client disabled
- 203: Attorney not found
- 204: Attorney already exists
- 205: Attorney disabled
- 206: Case not found
- 207: Case already exists
- 208: Case closed

### Financial Transactions (300-399)
- 300: Invalid amount
- 301: Invalid rate
- 302: Payment insufficient
- 303: Invoice not found
- 304: Invoice already paid
- 305: Invoice cancelled
- 306: Payment overdue
- 307: Invalid fee
- 308: Invalid retainer
- 309: Insufficient balance

### Time Tracking (400-499)
- 400: Time entry not found
- 401: Invalid time entry
- 402: Already invoiced
- 403: Invalid billable flag

### Input Validation (500-599)
- 500: Invalid email
- 501: Invalid name
- 502: Invalid specialization
- 503: Invalid title
- 504: Invalid description
- 505: Invalid status
- 506: Invalid due date
- 507: Invalid principal
- 508: Missing field

## Usage Examples

### Registering a Client
```clarity
(contract-call? .legal-practice register-client "John Doe Law Firm" 'SP2...)
```

### Creating a Case
```clarity
(contract-call? .legal-practice create-case u1 u1 "Contract Dispute Case" "Client seeking resolution for breach of contract")
```

### Recording Billable Time
```clarity
(contract-call? .legal-practice record-time u1 u1 "Research on contract law precedents" u120 true)
```

### Creating and Paying an Invoice
```clarity
(contract-call? .legal-practice create-invoice u1 u1 u1 u50000 u144)
(contract-call? .legal-practice pay-invoice u1 u50000)
```