# DRIFLY API CONTRACT v1.1
## Final Team-Approved Specification

**Project:** DRIFLY – Smart Fair Cost Sharing Platform  
**Version:** 1.1  
**Status:** Approved for implementation  
**Architecture:** Flutter → Serverpod → Python Flask  
**Currency:** INR  
**Detour allocation:** WEIGHTED

---

## 1. Architecture

### Communication flow

Flutter Frontend → Serverpod 4.2.0 Backend → External Providers / PostgreSQL / Python Flask

### Responsibilities

**Flutter**
- Collect driver and passenger details.
- Submit journey information.
- Display route, expenses and fare breakdown.

**Serverpod**
- Validate requests and manage journey data.
- Resolve missing coordinates.
- Calculate feasible routes and route segments.
- Retrieve fuel prices and toll information.
- Validate expense and occupancy data.
- Communicate with Python Flask.
- Validate and save calculation results.

**Python Flask**
- Calculate segment-wise fuel contributions.
- Calculate toll-crossing contributions.
- Calculate weighted detour contributions.
- Apply deterministic integer-paise rounding.
- Return detailed calculation results.

**PostgreSQL**
- Store journeys, members, route information, expenses, detours and calculation history.

---

## 2. Serverpod API Operations

| Endpoint | Responsibility |
|---|---|
| `journey.createJourney()` | Create journey and members |
| `route.calculateRoute()` | Calculate route, stops and segments |
| `expense.getExpenses()` | Retrieve fuel and toll information |
| `fare.calculateFareSplit()` | Send validated data to Flask and save results |
| `fare.getFareBreakdown()` | Retrieve saved fare results |

### Execution sequence

1. Create journey.
2. Calculate route.
3. Retrieve expenses.
4. Calculate fare split.
5. Retrieve fare breakdown.

Each dependent operation proceeds only after the previous operation succeeds.

---

## 3. Journey Creation Contract

### Endpoint

`journey.createJourney(JourneyCreateRequest request)`

### Request

```json
{
  "requestId": "REQ001",
  "totalMembers": 3,
  "currency": "INR",
  "fuelType": "PETROL",
  "driver": {
    "memberId": "M001",
    "name": "Driver",
    "startLocation": {
      "address": "Starting location"
    },
    "destination": {
      "address": "Final destination"
    },
    "vehicleMileageKmPerLitre": 40
  },
  "passengers": [
    {
      "memberId": "M002",
      "name": "Passenger 1",
      "pickupLocation": {
        "address": "Pickup location"
      },
      "dropLocation": {
        "address": "Drop location"
      }
    },
    {
      "memberId": "M003",
      "name": "Passenger 2",
      "pickupLocation": {
        "address": "Pickup location"
      },
      "dropLocation": {
        "address": "Drop location"
      }
    }
  ]
}
```

### Validation

- Driver is included in `totalMembers`.
- `passengers.length = totalMembers - 1`.
- Member IDs must be unique within the journey.
- Fuel type must be `PETROL` or `DIESEL`.
- Vehicle mileage must be greater than zero.
- Latitude and longitude must be supplied together.
- Supplied coordinates must be validated.
- Serverpod resolves missing coordinates.
- Serverpod generates `createdAt`.
- `requestId` supports duplicate-request protection.

### Response

```json
{
  "status": "SUCCESS",
  "journeyId": "J001",
  "requestId": "REQ001",
  "totalMembers": 3
}
```

---

## 4. Route Calculation Contract

### Endpoint

`route.calculateRoute(RouteCalculateRequest request)`

### Request

```json
{
  "journeyId": "J001"
}
```

### Response

```json
{
  "journeyId": "J001",
  "routeStatus": "SUCCESS",
  "totalDistanceMeters": 25000,
  "totalDurationSeconds": 3600,
  "geometry": {
    "format": "ENCODED_POLYLINE",
    "value": "encoded_route_geometry"
  },
  "stops": [
    {
      "stopId": "ST001",
      "memberId": "M001",
      "stopType": "DRIVER_START",
      "sequenceNumber": 1
    },
    {
      "stopId": "ST002",
      "memberId": "M002",
      "stopType": "PICKUP",
      "sequenceNumber": 2
    },
    {
      "stopId": "ST003",
      "memberId": "M002",
      "stopType": "DROP",
      "sequenceNumber": 3
    },
    {
      "stopId": "ST004",
      "memberId": "M001",
      "stopType": "DRIVER_DESTINATION",
      "sequenceNumber": 4
    }
  ],
  "segments": [
    {
      "segmentId": "S001",
      "startStopId": "ST001",
      "endStopId": "ST002",
      "startPositionMeters": 0,
      "endPositionMeters": 5000,
      "distanceMeters": 5000,
      "durationSeconds": 600,
      "geometry": {
        "format": "ENCODED_POLYLINE",
        "value": "segment_geometry"
      },
      "occupantIds": ["M001"]
    }
  ]
}
```

### Segment occupancy boundary rules

A segment represents travel from one ordered stop to the next.

- Segment occupancy uses the interval `[start position, end position)`.
- Members picked up at the segment's starting stop are included.
- Members dropped at the segment's ending stop remain occupants of that segment.
- Members picked up at the segment's ending stop are not occupants of the preceding segment.
- Members dropped at the segment's starting stop are not occupants of that segment.
- At a stop where drop-off and pickup both occur, drop-off is processed before pickup for determining the next segment's occupants.
- The driver remains an occupant throughout the journey.
- Every occupant ID must belong to the journey.
- Every segment must have valid positions and corresponding geometry.

### Route rules

- Driver's start and destination are fixed.
- Every passenger pickup must occur before their drop.
- All passenger pickup/drop events and the driver's final destination must be included.
- Stops must be returned in actual travel order.
- Optimization priority: minimize additional distance first, then travel time.

---

## 5. Expense Retrieval Contract

### Endpoint

`expense.getExpenses(ExpenseRequest request)`

### Request

```json
{
  "journeyId": "J001"
}
```

### Fuel information

```json
{
  "fuelType": "PETROL",
  "pricePaisePerLitre": 10500,
  "provider": "INDIANAPI",
  "priceStatus": "PROVIDER_RETRIEVED",
  "retrievedAt": "2026-12-20T10:00:00Z"
}
```

### Toll information

```json
{
  "tollId": "T001",
  "tollName": "Example Toll Plaza",
  "segmentId": "S002",
  "offsetMetersWithinSegment": 2500,
  "routePositionMeters": 12500,
  "latitude": 17.3500,
  "longitude": 78.5500,
  "amountPaise": 7500,
  "provider": "MAPPLS",
  "priceStatus": "PROVIDER_VERIFIED",
  "retrievedAt": "2026-12-20T10:00:00Z",
  "occupantIds": ["M001", "M002"]
}
```

### Toll lookup status

The expense response must include `tollLookupStatus`:

- `VERIFIED_WITH_TOLLS`: provider verified one or more tolls.
- `VERIFIED_NO_TOLLS`: provider verified that the route has no tolls.
- `UNAVAILABLE`: toll information could not be retrieved or verified.

An empty `tolls` array alone must never indicate that there are no tolls.

### Expense rules

- Fuel prices are retrieved automatically.
- Toll information and prices are retrieved automatically.
- Each toll identifies its route segment and offset within that segment.
- Toll occupants are determined at the actual toll-crossing position.
- Toll occupants must be actual journey members crossing that toll.
- Toll occupants must not automatically inherit all occupants of a broad route segment.
- Provider name and retrieval timestamp must be preserved.
- If required fuel or toll information cannot be retrieved or verified, stop final calculation and return an explicit error.
- No manual fallback and no assumed zero prices.
- A verified no-toll result is different from unavailable provider data.

All monetary examples are illustrative, not actual current provider prices.

---

## 6. Serverpod-to-Flask Calculation Contract

### Flask endpoint

`POST /calculate`

### Request

```json
{
  "calculationId": "CAL001",
  "journeyId": "J001",
  "currency": "INR",
  "fuel": {
    "fuelType": "PETROL",
    "pricePaisePerLitre": 10500,
    "vehicleMileageKmPerLitre": 40
  },
  "members": [
    {
      "memberId": "M001",
      "role": "DRIVER"
    },
    {
      "memberId": "M002",
      "role": "PASSENGER"
    }
  ],
  "segments": [
    {
      "segmentId": "S001",
      "startPositionMeters": 0,
      "endPositionMeters": 5000,
      "distanceMeters": 5000,
      "occupantIds": ["M001", "M002"]
    }
  ],
  "tolls": [
    {
      "tollId": "T001",
      "segmentId": "S001",
      "offsetMetersWithinSegment": 2500,
      "routePositionMeters": 2500,
      "amountPaise": 7500,
      "occupantIds": ["M001", "M002"]
    }
  ],
  "detours": [
    {
      "detourId": "D001",
      "baselineDistanceMeters": 2000,
      "actualDistanceMeters": 5000,
      "baselineFuelCostPaise": 4000,
      "actualFuelCostPaise": 10000,
      "additionalFuelCostPaise": 6000,
      "requestedByMemberIds": ["M002"],
      "beneficiaryIds": ["M001", "M002"],
      "allocationMethod": "WEIGHTED",
      "beneficiaryAllocations": [
        {
          "memberId": "M001",
          "allocationBasisPoints": 4000
        },
        {
          "memberId": "M002",
          "allocationBasisPoints": 6000
        }
      ]
    }
  ]
}
```

### 6.1 Weighted detour allocation rules

- Detour allocation method is always `WEIGHTED`.
- Record all members who requested the detour.
- Identify all actual beneficiaries.
- The driver may also be a beneficiary.
- Only beneficiaries pay the detour expense.
- Every beneficiary must have exactly one agreed allocation.
- Allocation uses integer `allocationBasisPoints`.
- Total allocation must equal exactly 10,000 basis points.
- Each allocation must be a non-negative integer.
- No duplicate beneficiary allocation is permitted.
- Allocation percentages must be agreed before calculation.
- Flask must never invent or automatically assign beneficiary allocations.
- Missing or invalid allocations cause a validation error.
- All calculations use integer paise.
- Total allocated contributions must equal the detour cost exactly.

Example:

| Beneficiary | Basis points | Share |
|---|---:|---:|
| Driver | 4,000 | 40% |
| Passenger | 6,000 | 60% |
| **Total** | **10,000** | **100%** |

For a ₹60 detour:
- Driver contribution: ₹24.
- Passenger contribution: ₹36.

### 6.2 Deterministic rounding

For each beneficiary:

`initialSharePaise = floor(detourCostPaise × allocationBasisPoints / 10000)`

After calculating initial shares:

1. Calculate the remaining paise.
2. Sort beneficiaries by `memberId` in ascending order.
3. Distribute remaining one-paise units in that order until the remainder is zero.
4. Verify that the sum of beneficiary contributions equals the original detour cost.

No floating-point money calculations are permitted.

### 6.3 Preventing detour double-counting

- Normal segment fuel costs are calculated from actual route segments.
- Actual route segments already include detour distance.
- The detour expense must contain only incremental additional expense.
- Compare actual detour fuel expense with the baseline non-detour fuel expense.
- `additionalFuelCostPaise = max(0, actualFuelCostPaise - baselineFuelCostPaise)`.
- Do not add the full actual detour fuel cost again.
- If a validated baseline cannot be established, do not add a separate detour fuel charge.

The implementation must define a consistent accounting method so the same fuel expense is not charged twice.

---

## 7. Flask Response Contract

### Successful response

```json
{
  "status": "SUCCESS",
  "calculationId": "CAL001",
  "journeyId": "J001",
  "currency": "INR",
  "totalFuelCostPaise": 100000,
  "totalTollCostPaise": 7500,
  "totalDetourCostPaise": 6000,
  "totalTripCostPaise": 113500,
  "members": [
    {
      "memberId": "M001",
      "fuelContributionPaise": 50000,
      "tollContributionPaise": 3750,
      "detourContributionPaise": 2400,
      "totalContributionPaise": 56150
    },
    {
      "memberId": "M002",
      "fuelContributionPaise": 50000,
      "tollContributionPaise": 3750,
      "detourContributionPaise": 3600,
      "totalContributionPaise": 57350
    }
  ],
  "segmentBreakdowns": [],
  "tollBreakdowns": [],
  "detourBreakdowns": [],
  "validation": {
    "isBalanced": true,
    "roundingAdjustmentPaise": 0
  }
}
```

### Required detailed breakdowns

**segmentBreakdowns**

Each segment record must contain:
- segmentId
- distanceMeters
- fuelCostPaise
- occupantIds
- individual member contributions

**tollBreakdowns**

Each toll record must contain:
- tollId
- segmentId
- offsetMetersWithinSegment
- amountPaise
- occupantIds
- individual member contributions

**detourBreakdowns**

Each detour record must contain:
- detourId
- baseline and actual expense information
- incremental detour cost
- beneficiary IDs
- agreed basis-point allocations
- final allocated contribution per beneficiary

### Calculation validation

- Every segment occupant must be a valid journey member.
- Every toll occupant must be a valid member crossing the toll.
- Every beneficiary must belong to the journey.
- Every beneficiary must have one valid agreed allocation.
- Every allocation must total 10,000 basis points.
- No member may be charged for segments they did not travel.
- No member may be charged for tolls they did not cross.
- Only detour beneficiaries pay detour expenses.
- All contribution amounts must be non-negative.
- The sum of member contributions must equal total trip cost exactly.

---

## 8. Fare Breakdown Endpoint

### Endpoint

`fare.getFareBreakdown(FareBreakdownRequest request)`

### Request

```json
{
  "journeyId": "J001",
  "calculationId": "CAL001"
}
```

### Response

Return:
- Journey details.
- Driver and passenger details.
- Route stops and segments.
- Member-wise distance.
- Fuel provider and retrieval timestamp.
- Toll provider and retrieval timestamp.
- Toll lookup status.
- Segment-wise fuel contributions.
- Toll-wise contributions.
- Detour-wise beneficiary allocations.
- Final contribution per member.
- Total journey cost.
- Calculation version and timestamp.

---

## 9. Database Design

Recommended initial tables:

1. `journey`
2. `member`
3. `route_stop`
4. `route_segment`
5. `segment_occupant`
6. `expense`
7. `toll_record`
8. `toll_occupant`
9. `detour`
10. `detour_beneficiary`
11. `fare_calculation`
12. `fare_breakdown`

### Database constraints

- Unique member ID within a journey.
- Unique request ID for idempotency.
- Valid foreign-key relationships.
- Non-negative monetary values.
- Valid segment and toll occupancy references.
- Basis-point allocation total of 10,000 for each detour.
- Preserve calculation input and provider snapshots for historical reproducibility.
- Store calculation version and timestamps.

---

## 10. Error Response Contract

All errors must use a consistent structure.

```json
{
  "status": "ERROR",
  "requestId": "REQ001",
  "error": {
    "code": "FUEL_PRICE_UNAVAILABLE",
    "message": "Fuel price could not be retrieved.",
    "details": {}
  }
}
```

### Error codes

- `INVALID_REQUEST`
- `INVALID_MEMBER_COUNT`
- `DUPLICATE_MEMBER_ID`
- `DUPLICATE_REQUEST`
- `LOCATION_NOT_FOUND`
- `INVALID_COORDINATES`
- `ROUTE_NOT_FEASIBLE`
- `ROUTE_PROVIDER_FAILED`
- `FUEL_PRICE_UNAVAILABLE`
- `TOLL_DATA_UNAVAILABLE`
- `INVALID_SEGMENT_OCCUPANT`
- `INVALID_TOLL_OCCUPANT`
- `INVALID_DETOUR_BENEFICIARY`
- `INVALID_DETOUR_ALLOCATION`
- `EXPENSE_DATA_INCOMPLETE`
- `CALCULATION_FAILED`
- `CALCULATION_MISMATCH`
- `INVALID_CALCULATION_RESPONSE`
- `FLASK_API_UNAVAILABLE`
- `CALCULATION_TIMEOUT`
- `DATABASE_ERROR`

All error responses must preserve the relevant request context.

---

## 11. Security and Integration Rules

- Flutter communicates only with Serverpod.
- Flutter must never call Flask directly.
- Flask must not receive unnecessary raw location or personal information.
- Provider credentials must remain on the backend.
- Validate all incoming and outgoing API data.
- Use HTTPS for deployed service communication.
- Set reasonable request timeouts.
- Do not expose secrets in logs or client responses.
- Use request IDs and calculation IDs to trace requests.
- Prevent duplicate journey creation and duplicate calculation processing.

---

## 12. Implementation Order

### Flutter developer
1. Journey input forms.
2. Request and response models.
3. Serverpod client integration.
4. Route and expense screens.
5. Fare breakdown screen.
6. Error handling and UI testing.

### Serverpod developer
1. Database models and migrations.
2. Journey endpoint.
3. Route endpoint.
4. Fuel and toll provider integration.
5. Fare endpoint.
6. Flask communication.
7. Fare result persistence.

### Flask developer
1. Request validation.
2. Segment-wise fuel calculation.
3. Toll contribution calculation.
4. Weighted detour allocation.
5. Integer-paise rounding.
6. Detailed response generation.
7. Unit and API testing.

### Final integration
1. Connect Flutter to Serverpod.
2. Connect Serverpod to Flask.
3. Test all endpoints.
4. Test provider failures.
5. Test fare balance and rounding.
6. Deploy and test the complete application.

---

## 13. Change Management

- Version 1.1 is the agreed implementation baseline.
- All developers must use the same field names, data types and calculation rules.
- Any proposed change must be discussed and approved by the team.
- Approved changes must be documented in a new contract version.
- No developer should silently change the shared API contract.

**End of DRIFLY API Contract v1.1**