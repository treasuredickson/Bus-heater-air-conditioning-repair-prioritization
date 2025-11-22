# Bus Heater Air Conditioning Repair Prioritization

Passenger comfort platform triaging HVAC repairs, prioritizing seasonal needs, and ensuring rider comfort.

## Overview

This smart contract system provides a blockchain-based solution for managing bus HVAC (heating, ventilation, and air conditioning) repair requests in transit operations. By leveraging the Stacks blockchain and Clarity smart contracts, the platform creates a transparent and efficient system for triaging complaints, prioritizing repairs based on seasonal urgency, and ensuring passenger comfort across the fleet.

## Purpose

The Bus HVAC Repair Prioritization system addresses critical passenger comfort and operational challenges by:

- **Triaging HVAC Complaints**: Systematically categorizing and evaluating temperature control issues reported by drivers and passengers
- **Prioritizing Seasonal Repairs**: Adjusting repair urgency based on weather conditions and seasonal demand patterns
- **Coordinating Maintenance**: Streamlining communication between drivers, dispatchers, and maintenance teams
- **Tracking Completion**: Monitoring repair workflow from complaint submission to verification
- **Ensuring Passenger Comfort**: Maintaining consistent climate control across the fleet to improve rider experience

## Key Features

### Complaint Management
- Submit detailed HVAC complaints with bus ID, issue type, and severity
- Categorize issues (heating failure, AC failure, thermostat malfunction, poor airflow, noise)
- Record reporter information (driver, passenger, inspector)
- Generate unique complaint IDs for tracking

### Seasonal Prioritization
- Dynamic priority adjustment based on current season (winter, spring, summer, fall)
- Elevated urgency for heating issues in winter and AC issues in summer
- Smart scheduling to align repairs with operational needs
- Temperature-aware work order generation

### Issue Tracking
- Real-time bus HVAC status monitoring (operational, needs-service, out-of-service)
- Historical complaint tracking per vehicle
- Pattern recognition for recurring issues
- Fleet-wide comfort metrics

### Maintenance Workflow
- Automated work order creation linked to complaints
- Priority scoring system combining severity and seasonal factors
- Technician assignment and task management
- Repair verification and quality control

### Reporting & Analytics
- Bus-level complaint history
- Seasonal repair trend analysis
- Technician performance metrics
- Fleet comfort compliance tracking

## Technical Architecture

### Smart Contracts

The platform consists of the following Clarity smart contract:

- **hvac-repair-prioritizer**: Core contract managing complaints, seasonal prioritization, work orders, and repair verification

### Data Structures

- **Complaints**: Bus ID, issue type, severity, season, reporter details
- **Work Orders**: Complaint ID, priority score, assigned technician, status
- **Bus HVAC Status**: Current operational state, last service date, complaint count
- **Seasonal Factors**: Priority multipliers for different issue types by season
- **Technician Records**: Assignment history, completed repairs, performance ratings

## Use Cases

### Winter Operations
1. Driver reports heating system failure on Route 42
2. System identifies complaint during winter season
3. Automated priority boost due to passenger safety concerns
4. High-priority work order created immediately
5. Maintenance team dispatched within target timeframe
6. Repair completed and verified before next service day

### Summer HVAC Management
1. Passengers report weak AC on multiple buses via mobile app
2. Pattern analysis identifies aging compressor units
3. Summer season triggers elevated priority for AC repairs
4. Preventive maintenance scheduled for entire affected fleet segment
5. Repairs coordinated during overnight maintenance windows
6. Verification testing ensures adequate cooling before deployment

### Maintenance Planning
1. Dispatcher reviews fleet-wide HVAC status dashboard
2. Identifies buses with pending seasonal maintenance
3. Schedules repairs during low-demand periods
4. Balances workload across maintenance team
5. Tracks completion rates and passenger comfort metrics
6. Generates reports for operations management

## Benefits

- **Improved Rider Experience**: Consistent climate control increases passenger satisfaction
- **Operational Efficiency**: Prioritized repairs reduce out-of-service time
- **Seasonal Responsiveness**: Smart scheduling aligns repairs with weather patterns
- **Cost Management**: Preventive maintenance reduces emergency repair costs
- **Accountability**: Blockchain immutability ensures transparent work order tracking
- **Data-Driven Decisions**: Historical trends inform fleet replacement strategies

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for contract deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/treasuredickson/Bus-heater-air-conditioning-repair-prioritization.git

# Navigate to project directory
cd Bus-heater-air-conditioning-repair-prioritization

# Install dependencies
npm install

# Run tests
clarinet test

# Check contract syntax
clarinet check
```

### Deployment

```bash
# Deploy to Stacks testnet
clarinet deploy --testnet

# Deploy to Stacks mainnet
clarinet deploy --mainnet
```

## Contract Interactions

### Submit Complaint
```clarity
(contract-call? .hvac-repair-prioritizer submit-complaint 
  bus-id 
  issue-type 
  severity 
  current-season 
  description)
```

### Create Work Order
```clarity
(contract-call? .hvac-repair-prioritizer create-work-order 
  complaint-id 
  assigned-technician)
```

### Update Seasonal Priority
```clarity
(contract-call? .hvac-repair-prioritizer update-seasonal-factors 
  season 
  issue-type 
  multiplier)
```

### Complete Repair
```clarity
(contract-call? .hvac-repair-prioritizer complete-repair 
  work-order-id 
  verification-notes)
```

## Seasonal Priority Matrix

### Winter Priority Boosts
- Heating failures: 3x multiplier
- Thermostat issues: 2x multiplier
- AC failures: 0.5x multiplier (lower priority)

### Summer Priority Boosts
- AC failures: 3x multiplier
- Poor airflow: 2x multiplier
- Heating failures: 0.5x multiplier (lower priority)

### Spring/Fall Balance
- All issues: Standard 1x multiplier
- Preventive maintenance focus

## Integration Points

- **Fleet Management Systems**: Real-time bus location and service schedules
- **Weather APIs**: Automated seasonal adjustments based on local forecasts
- **Mobile Apps**: Driver and passenger complaint submission
- **Maintenance Management**: Work order integration with shop scheduling
- **Analytics Dashboards**: Executive reporting and KPI tracking

## Future Enhancements

- Predictive maintenance using ML models trained on historical data
- Integration with onboard IoT temperature sensors for automated complaints
- Passenger comfort feedback collection via QR codes
- Real-time dispatch rerouting for buses with critical HVAC failures
- Mobile technician app for field work order management
- Warranty tracking and parts inventory management

## License

MIT License - See LICENSE file for details

## Support

For questions, issues, or contributions, please open an issue on GitHub or contact the development team.

## Acknowledgments

Built with Clarinet and Clarity for the Stacks blockchain ecosystem. Designed to improve passenger comfort and operational efficiency in public transit systems.
