// Default constants from PRD section 7 and ARCHITECTURE.
const double defaultTariffPerKwh = 1444.70;

const double minHoursPerDay = 0.0;
const double maxHoursPerDay = 24.0;
const double whatIfHoursStep = 0.5;
const int minDaysPerMonth = 0;
const int maxDaysPerMonth = 31;
const int whatIfDaysStep = 1;
const double wattsPerKilowatt = 1000.0;

const int minPasswordLength = 8;

const double wasteShareThreshold = 0.30;
const int minDevicesForShareRule = 3;

const double defaultAcWatt = 800.0;
const double defaultRefrigeratorWatt = 100.0;
const double defaultWashingMachineWatt = 400.0;
const double defaultFanWatt = 50.0;
const double defaultLampWatt = 10.0;

const double maxAcHoursPerDay = 8.0;
const double maxWashingMachineHoursPerDay = 2.0;
const double maxFanHoursPerDay = 12.0;
const double maxLampHoursPerDay = 12.0;
const double maxOtherHoursPerDay = 12.0;

const double progressiveBlockLimitKwh = 200.0;
const double progressiveOverLimitMultiplier = 1.25;

// Sample household data from PRD section 7.6.
const double sampleAcWatt = 800.0;
const double sampleAcHoursPerDay = 9.0;
const int sampleAcDaysPerMonth = 30;

const double sampleRefrigeratorWatt = 100.0;
const double sampleRefrigeratorHoursPerDay = 24.0;
const int sampleRefrigeratorDaysPerMonth = 30;

const double sampleWashingMachineWatt = 400.0;
const double sampleWashingMachineHoursPerDay = 1.0;
const int sampleWashingMachineDaysPerMonth = 12;

const double sampleFanWatt = 50.0;
const double sampleFanHoursPerDay = 8.0;
const int sampleFanDaysPerMonth = 30;

const double sampleLampWatt = 40.0;
const double sampleLampHoursPerDay = 6.0;
const int sampleLampDaysPerMonth = 30;
