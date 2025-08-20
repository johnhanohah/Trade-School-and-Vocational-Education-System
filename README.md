# Trade School and Vocational Education System

A comprehensive blockchain-based system for managing trade schools and vocational education programs using Clarity smart contracts on the Stacks blockchain.

## System Overview

This system provides a decentralized platform for managing all aspects of vocational education, from student enrollment to job placement tracking. It ensures transparency, accountability, and efficient resource management across the entire educational ecosystem.

## Core Features

### 1. Student Management (`student-registry.clar`)
- Student enrollment and profile management
- Academic progress tracking
- Skill assessment and certification records
- Financial aid and payment tracking

### 2. Apprenticeship Program (`apprenticeship-manager.clar`)
- Apprenticeship opportunity creation and management
- Student-employer matching system
- Progress milestone tracking
- Completion certification

### 3. Employer Partnership (`employer-partnership.clar`)
- Employer registration and verification
- Partnership agreement management
- Job posting and placement tracking
- Salary outcome reporting

### 4. Equipment and Resource Sharing (`equipment-manager.clar`)
- Workshop equipment inventory management
- Resource booking and scheduling system
- Maintenance tracking and cost sharing
- Usage analytics and optimization

### 5. Certification and Licensing (`certification-system.clar`)
- Industry certification tracking
- Licensing requirement management
- Exam scheduling and results
- Credential verification system

## Key Benefits

- **Transparency**: All placement rates, salary outcomes, and progress metrics are recorded on-chain
- **Accountability**: Immutable records ensure accurate reporting and compliance
- **Efficiency**: Automated matching and resource allocation reduce administrative overhead
- **Trust**: Blockchain verification builds confidence among students, employers, and institutions

## Smart Contract Architecture

The system consists of five interconnected smart contracts:

1. **Student Registry**: Central hub for student data and academic records
2. **Apprenticeship Manager**: Handles apprenticeship programs and placements
3. **Employer Partnership**: Manages employer relationships and job opportunities
4. **Equipment Manager**: Coordinates shared resources and workshop equipment
5. **Certification System**: Tracks certifications, licenses, and industry credentials

## Data Types

- **Students**: Profile, skills, progress, financial status
- **Employers**: Company info, partnership terms, job offerings
- **Apprenticeships**: Program details, requirements, milestones
- **Equipment**: Inventory, availability, maintenance records
- **Certifications**: Requirements, exams, credentials, expiration dates

## Getting Started

1. Install dependencies: `npm install`
2. Run tests: `npm test`
3. Deploy contracts: `clarinet deploy`
4. Initialize system data using the provided scripts

## Testing

The system includes comprehensive tests using Vitest to ensure all functionality works correctly:

- Unit tests for each contract function
- Integration tests for cross-contract interactions
- Edge case and error handling tests
- Performance and gas optimization tests

## Deployment

Use Clarinet for local development and testing, then deploy to Stacks mainnet or testnet as needed.
