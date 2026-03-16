
## Overview

HealthNet is a Clarity smart contract that provides a decentralized patient record vault system. It ensures that medical records are stored immutably on the blockchain while maintaining proper access control, patient privacy, and comprehensive audit logging.

## Key Features

### 🔒 Security & Privacy
- **Immutable Records**: All medical records are permanently stored on the blockchain
- **Hash-based Privacy**: Personal information is stored as cryptographic hashes
- **Access Control**: Multi-level permission system for healthcare providers
- **Emergency Access**: Controlled emergency access with audit trails

### 👥 User Management
- **Patient Registration**: Self-sovereign patient identity management
- **Provider Verification**: Healthcare provider credential verification system
- **Permission Management**: Granular access control for medical data

### 📋 Record Management
- **Multiple Record Types**: General, Emergency, Prescription, Lab Results, Diagnostic
- **Encryption Support**: Optional encryption for sensitive data
- **Metadata Storage**: Comprehensive record metadata tracking
- **Audit Logging**: Complete access history for all operations

## Smart Contract Structure

### Core Components

#### Data Maps
- `patients`: Patient identity and basic information (hashed)
- `medical-records`: Medical record data and metadata
- `healthcare-providers`: Provider credentials and verification status
- `patient-permissions`: Access permissions between patients and providers
- `access-audit-log`: Comprehensive audit trail of all access attempts

#### Access Levels
- **ACCESS-NONE (0)**: No access
- **ACCESS-READ (1)**: Read-only access to records
- **ACCESS-WRITE (2)**: Can add new records
- **ACCESS-FULL (3)**: Complete access (read, write, manage permissions)

#### Record Types
- **RECORD-TYPE-GENERAL (1)**: General medical records
- **RECORD-TYPE-EMERGENCY (2)**: Emergency medical information
- **RECORD-TYPE-PRESCRIPTION (3)**: Prescription records
- **RECORD-TYPE-LAB-RESULT (4)**: Laboratory test results
- **RECORD-TYPE-DIAGNOSTIC (5)**: Diagnostic imaging and reports

## Public Functions

### Patient Functions
- `register-patient`: Register a new patient with hashed personal data
- `grant-provider-access`: Grant access permissions to healthcare providers
- `revoke-provider-access`: Remove provider access permissions
- `get-patient-info`: Retrieve patient information (patient only)

### Provider Functions
- `register-provider`: Register as a healthcare provider
- `add-medical-record`: Add new medical records for patients
- `get-medical-record`: Retrieve medical records (with access control)
- `emergency-access-record`: Emergency access to critical medical data

### Administrative Functions
- `verify-provider`: Verify healthcare provider credentials (contract owner only)
- `toggle-emergency-access`: Enable/disable emergency access system

### Query Functions
- `get-provider-info`: Get healthcare provider information
- `get-access-permissions`: View access permissions
- `get-audit-log-entry`: Access audit log entries
- `get-contract-stats`: Get system statistics

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-NOT-AUTHORIZED | Insufficient permissions |
| 101 | ERR-PATIENT-NOT-FOUND | Patient ID not found |
| 102 | ERR-RECORD-NOT-FOUND | Medical record not found |
| 103 | ERR-PROVIDER-NOT-AUTHORIZED | Provider not authorized/verified |
| 104 | ERR-INVALID-PATIENT-ID | Invalid patient identifier |
| 105 | ERR-INVALID-RECORD-ID | Invalid record identifier |
| 106 | ERR-RECORD-ALREADY-EXISTS | Duplicate record attempt |
| 107 | ERR-EMERGENCY-ACCESS-DENIED | Emergency access not permitted |
| 108 | ERR-AUDIT-LOG-FAILED | Audit logging failed |
| 109 | ERR-PATIENT-ALREADY-REGISTERED | Patient already exists |
| 110 | ERR-INVALID-HASH | Invalid hash format |

## Usage Examples

### Register a Patient
```clarity
(contract-call? .patient-record-vault register-patient 
  0x1234567890abcdef1234567890abcdef12345678  ;; name-hash
  0xfedcba0987654321fedcba0987654321fedcba09  ;; dob-hash
  0x1111222233334444555566667777888899990000) ;; emergency-contact-hash
```

### Add Medical Record
```clarity
(contract-call? .patient-record-vault add-medical-record
  u1     ;; patient-id
  u1     ;; record-type (general)
  0xabcdef1234567890abcdef1234567890abcdef12  ;; data-hash
  0x1234567890abcdef1234567890abcdef12345678  ;; metadata-hash
  true   ;; is-encrypted
  false) ;; emergency-accessible
```

## Security Considerations

1. **Data Privacy**: All personal information is hashed before storage
2. **Access Control**: Multi-layered permission system prevents unauthorized access
3. **Audit Trail**: Complete logging of all access attempts for accountability
4. **Emergency Protocols**: Controlled emergency access with proper verification
5. **Provider Verification**: Healthcare providers must be verified before accessing records

## Development Setup

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet/) - Clarity development environment
- Node.js (for testing)

### Installation
```bash
# Clone the repository
git clone <repository-url>
cd healthnet

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Testing
The contract includes comprehensive test suites covering:
- Patient registration and management
- Provider verification workflows
- Medical record CRUD operations
- Access control mechanisms
- Emergency access scenarios
- Audit logging functionality

## Architecture Benefits

### Blockchain Advantages
- **Immutability**: Records cannot be altered or deleted
- **Decentralization**: No single point of failure
- **Transparency**: All transactions are auditable
- **Interoperability**: Standardized interface for healthcare systems

### Privacy Protection
- **Hash Storage**: Personal data stored as cryptographic hashes
- **Access Control**: Granular permissions system
- **Audit Trails**: Complete access history for compliance

### Healthcare Compliance
- **Data Integrity**: Blockchain ensures record authenticity
- **Access Logging**: HIPAA-compliant audit trails
- **Patient Sovereignty**: Patients control their data access

## Future Enhancements

1. **Multi-Signature Support**: Require multiple approvals for sensitive operations
2. **Time-Based Access**: Temporary access permissions with automatic expiration
3. **Integration APIs**: RESTful APIs for healthcare system integration
4. **Mobile Applications**: Patient and provider mobile interfaces
5. **Analytics Dashboard**: Healthcare analytics and reporting tools

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## Support

For support and questions:
- Create an issue on the repository
- Review the documentation
- Check existing test cases for usage examples

---

**HealthNet - Securing Healthcare Data on the Blockchain** 🏥⛓️