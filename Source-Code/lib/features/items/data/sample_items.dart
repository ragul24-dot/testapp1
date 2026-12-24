import '../domain/item_model.dart';

/// Starter neighbourhood reports used to preview the Findora project setup.
const List<ItemReport> sampleNeighbourhoodItems = [
  ItemReport(
    id: 'item-101',
    title: 'Silver keyring with green lanyard',
    description:
        'Set of three house keys and a small brass fob found near the park bench by the north entrance.',
    type: ReportType.found,
    status: ReportStatus.open,
    category: ItemCategory.keys,
    neighbourhood: 'Maple Grove',
    landmark: 'Maple Park North Gate',
    distanceLabel: '250 m away',
    timeAgo: '18m ago',
    reporterName: 'Ananya R.',
  ),
  ItemReport(
    id: 'item-102',
    title: 'Orange tabby cat wearing blue collar',
    description:
        'Friendly indoor cat slipped out this morning. Responds to "Milo". No bell on the collar.',
    type: ReportType.lost,
    status: ReportStatus.open,
    category: ItemCategory.pets,
    neighbourhood: 'Cedar Lane',
    landmark: 'Near Corner Bakery',
    distanceLabel: '450 m away',
    timeAgo: '1h ago',
    reporterName: 'Karthik M.',
  ),
  ItemReport(
    id: 'item-103',
    title: 'Black leather bifold wallet',
    description:
        'Dropped along the evening walk path. Contains transit card; happy to verify initials.',
    type: ReportType.lost,
    status: ReportStatus.open,
    category: ItemCategory.wallets,
    neighbourhood: 'Oakridge',
    landmark: 'Oakridge Bus Stop #4',
    distanceLabel: '700 m away',
    timeAgo: '3h ago',
    reporterName: 'Priya S.',
  ),
  ItemReport(
    id: 'item-104',
    title: 'Wireless earbuds in white charging case',
    description:
        'Picked up from the community library reading table and left at the front desk.',
    type: ReportType.found,
    status: ReportStatus.reunited,
    category: ItemCategory.electronics,
    neighbourhood: 'Maple Grove',
    landmark: 'Neighbourhood Library',
    distanceLabel: '900 m away',
    timeAgo: 'Yesterday',
    reporterName: 'Dev K.',
  ),
];
