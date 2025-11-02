# Invoice Factoring Protocol

A decentralized invoice financing platform that enables businesses to sell outstanding invoices for immediate liquidity while providing investment opportunities for funders.

## Overview

The Invoice Factoring Protocol bridges the gap between businesses needing working capital and investors seeking returns by creating a transparent, blockchain-based marketplace for invoice financing. This system tokenizes invoices, facilitates sales to investors, manages payment collections, and distributes returns automatically.

## Features

### Core Functionality

- **Invoice Tokenization**: Convert outstanding invoices into tradeable digital assets
- **Marketplace Operations**: Enable businesses to list invoices for sale to investors
- **Investor Participation**: Allow investors to purchase invoice tokens at discounted rates
- **Payment Management**: Track and collect payments from invoice debtors
- **Automated Distribution**: Distribute returns to investors upon payment collection
- **Risk Assessment**: On-chain tracking of invoice status and payment history

### Key Benefits

- **Immediate Liquidity**: Businesses access working capital without traditional lending
- **Investment Returns**: Investors earn returns from the discount spread
- **Transparency**: All transactions and payment status recorded on-chain
- **Reduced Risk**: Cryptographic verification of invoice authenticity
- **Automated Settlement**: Smart contracts handle payment distribution

## Technical Architecture

### Smart Contract Components

The system leverages Clarity smart contracts on the Stacks blockchain to ensure:

- Tamper-proof invoice records
- Automated payment processing
- Fair distribution mechanisms
- Transparent transaction history
- Secure fund management

### Invoice Lifecycle

1. **Tokenization**: Business submits invoice details, contract mints token
2. **Listing**: Invoice token listed on marketplace with discount rate
3. **Purchase**: Investors buy invoice tokens, funds transferred to business
4. **Collection**: System tracks payment from debtor
5. **Distribution**: Upon payment, returns distributed to token holders
6. **Settlement**: Transaction completed, records finalized

## Use Cases

- **Small Business Financing**: Convert receivables to immediate cash
- **Supply Chain Finance**: Suppliers get paid while awaiting customer payment
- **Cash Flow Management**: Bridge payment gaps without debt
- **Investment Diversification**: Alternative investment vehicle for funders
- **Cross-Border Trade**: International invoice financing without bank intermediaries

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for deployment
- Understanding of invoice financing concepts

### Installation

```bash
# Clone the repository
git clone https://github.com/chuchu7b7/Invoice-Factoring-Protocol.git

# Navigate to project directory
cd Invoice-Factoring-Protocol

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific test file
clarinet test tests/invoice-factoring-manager_test.ts
```

### Deployment

```bash
# Deploy to Devnet
clarinet integrate

# Deploy to Testnet/Mainnet
clarinet deploy --testnet
```

## Contract Interface

### Key Functions

- `tokenize-invoice`: Create a new invoice token with payment details
- `list-invoice`: List invoice for sale at specified discount rate
- `purchase-invoice`: Invest in invoice by purchasing token shares
- `record-payment`: Record debtor payment to invoice
- `distribute-returns`: Distribute collected payment to investors
- `get-invoice-status`: Check current status of invoice

### Data Structures

- **Invoices**: Store invoice metadata, amounts, due dates, and status
- **Token Ownership**: Track investor shares in invoice tokens
- **Payment Records**: Record payment history and collection status
- **Discount Rates**: Store agreed-upon financing costs

## Security Considerations

- Only authorized businesses can tokenize invoices
- Investor funds held in escrow until distribution
- Payment verification required before distribution
- Access controls prevent unauthorized modifications
- Audit trail for all transactions

## Economic Model

### Discount Rate Mechanism
- Businesses receive invoice value minus discount
- Discount rate reflects time to payment and risk
- Investors profit from discount spread

### Fee Structure
- Platform fees for listing and transaction processing
- Transparent fee calculation on-chain
- Fee distribution to protocol stakeholders

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with clear description

## License

MIT License - see LICENSE file for details

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Contact the development team
- Review documentation in `/docs`

## Roadmap

- [ ] Credit scoring integration
- [ ] Multi-investor pooling
- [ ] Insurance mechanisms for defaults
- [ ] Secondary market for invoice tokens
- [ ] Integration with accounting software
- [ ] Automated credit line facilities

## Acknowledgments

Built with Clarity smart contracts on the Stacks blockchain, providing businesses with decentralized access to working capital while creating investment opportunities in the real economy.
