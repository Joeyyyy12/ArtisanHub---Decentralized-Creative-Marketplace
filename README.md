# ArtisanHub - Decentralized Creative Marketplace

ArtisanHub is a comprehensive blockchain-based marketplace built on Stacks that empowers digital creators to sell their products, build communities, and earn rewards through the native AHT (ArtisanHub Token) system.

## 🎨 Features

### Creator Economy
- **Creator Profiles**: Comprehensive profiles with display names, bios, specialties, and verification status
- **Product Listings**: Create and manage digital products with descriptions, previews, and custom pricing
- **Collections**: Group related products into curated collections
- **Earnings Tracking**: Transparent earnings and sales analytics

### Marketplace Functions
- **Secure Purchases**: STX-based transactions with automatic fee distribution
- **Digital Asset Access**: Immediate access to purchased digital content
- **Product Reviews**: Community-driven rating system with verified purchase badges
- **Wishlist System**: Save products for future purchase

### Token Economy (AHT)
- **Creator Rewards**: 
  - 200 AHT for first sale milestone
  - 50 AHT for each product created
  - 30 AHT for writing reviews
- **Buyer Incentives**: 25 AHT for each purchase
- **Referral Program**: 100 AHT for successful referrals
- **Token Transfers**: Full ERC-20 compatible token functionality

### Community Features
- **Review System**: 1-5 star ratings with written reviews
- **Verification**: Creator verification badges for trusted sellers
- **Referral Network**: Earn tokens by bringing new users to the platform

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet configured

### Installation
```bash
# Clone the repository
git clone https://github.com/your-repo/artisanhub
cd artisanhub

# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

## 📋 Usage Examples

### Creating a Creator Profile
```clarity
(contract-call? .artisanhub create-profile 
  "Digital Artist Pro" 
  "Professional digital artist specializing in NFT artwork and design services" 
  "Digital Art")
```

### Listing a Product
```clarity
(contract-call? .artisanhub create-product 
  "Premium Logo Design Package"
  "Complete branding package including logo variations, color schemes, and brand guidelines. Perfect for startups and small businesses looking to establish their visual identity."
  "Design Services"
  u5000000  ;; 5 STX
  "https://ipfs.io/ipfs/QmYourDigitalAsset"
  "https://ipfs.io/ipfs/QmYourPreview"
  "logo,branding,design,startup,business")
```

### Purchasing a Product
```clarity
(contract-call? .artisanhub purchase-product u1)
```

### Adding a Product Review
```clarity
(contract-call? .artisanhub add-product-review 
  u1 
  u5 
  "Excellent work! The designer delivered exactly what I needed and communication was great throughout the process.")
```

## 🏗️ Smart Contract Architecture

### Core Data Structures

- **creator-profiles**: User profiles with earnings, ratings, and activity metrics
- **products**: Product listings with metadata, pricing, and performance stats
- **orders**: Purchase records with payment details and access control
- **product-reviews**: Community reviews with verified purchase status
- **collections**: Curated product groupings by creators
- **wishlists**: User product favorites
- **referrals**: Referral relationship tracking

### Token Economics

- **Supply**: 500,000 AHT total supply
- **Decimals**: 6 decimal places
- **Distribution**: Rewards distributed for platform engagement
- **Platform Fee**: 3% on all sales

## 🛡️ Security Features

- **Access Controls**: Creator-only product management
- **Purchase Verification**: Prevents self-purchases
- **Review Authentication**: Links reviews to verified purchases  
- **Fee Protection**: Automated platform fee collection
- **Ownership Validation**: Ensures creators own products in collections

## 🧪 Testing

The contract includes comprehensive test coverage for:
- Token minting and transfers
- Product creation and management
- Purchase flows and fee distribution
- Review system integrity
- Profile management
- Collection functionality

Run tests with:
```bash
clarinet test
```

## 📊 Platform Analytics

Track key metrics through read-only functions:
- Creator performance and earnings
- Product popularity and ratings  
- Platform revenue and growth
- User engagement patterns

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarinet Documentation](https://book.clarity-lang.org/)
- [Smart Contract Repository](https://github.com/your-repo/artisanhub)

## 💬 Support

For support and questions:
- Open an issue on GitHub
- Join our Discord community
- Follow us on Twitter [@ArtisanHub]

---

Built with ❤️ on Stacks blockchain
