export interface RetailCatalogEntry {
  skuId: string;
  merchant: string;
  branchState: string;
  category: string;
  taxCode: 'SST-6' | 'SST-8' | 'EXEMPT';
  typicalPriceMYR: number;
  keywords: string[];
}

export const MALAYSIAN_RETAIL_CATALOG: RetailCatalogEntry[] = [
  {
    skuId: 'MY-00001',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00002',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 67.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00003',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00004',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00005',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00006',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00007',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00008',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00009',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00010',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 20.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00011',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 159.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00012',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 144,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00013',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 114.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00014',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 53.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00015',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00016',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00017',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 101.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00018',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 76.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00019',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 26,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00020',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00021',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 45.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00022',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 68.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00023',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00024',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00025',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00026',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00027',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00028',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00029',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00030',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00031',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 160.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00032',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00033',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 115.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00034',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00035',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 49.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00036',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00037',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 102.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00038',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00039',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00040',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00041',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00042',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 70,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00043',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 26.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00044',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00045',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00046',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00047',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00048',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00049',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00050',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00051',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 161.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00052',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00053',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 116.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00054',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00055',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00056',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00057',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 79.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00058',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00059',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00060',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00061',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00062',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 71.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00063',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00064',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00065',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00066',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00067',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00068',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00069',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00070',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00071',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 163.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00072',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 147.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00073',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 118,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00074',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00075',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00076',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00077',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 81.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00078',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00079',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00080',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00081',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00082',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 72.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00083',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00084',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00085',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00086',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00087',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00088',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00089',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00090',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 25.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00091',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 164.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00092',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00093',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 119.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00094',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 58.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00095',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00096',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00097',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 82.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00098',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00099',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 31,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00100',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00101',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 50.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00102',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 73.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00103',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00104',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00105',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00106',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00107',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00108',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00109',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00110',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00111',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 165.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00112',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00113',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 120.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00114',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00115',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00116',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00117',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 83.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00118',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 59,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00119',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00120',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00121',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00122',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00123',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00124',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00125',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00126',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00127',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00128',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00129',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 98.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00130',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00131',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 166.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00132',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00133',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 98,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00134',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00135',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00136',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00137',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 84.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00138',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 60.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00139',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00140',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00141',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 52.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00142',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00143',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00144',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00145',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00146',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00147',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00148',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00149',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 100,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00150',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00151',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 168.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00152',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 129,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00153',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 99.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00154',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00155',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00156',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00157',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 86.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00158',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 61.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00159',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00160',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00161',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 54.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00162',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00163',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00164',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00165',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00166',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00167',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00168',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00169',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 101.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00170',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 30.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00171',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00172',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 130.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00173',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 100.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00174',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00175',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00176',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00177',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 87.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00178',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 62.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00179',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 36,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00180',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00181',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 55.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00182',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00183',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00184',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00185',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00186',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00187',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00188',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00189',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 102.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00190',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 8.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00191',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00192',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 131.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00193',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 101.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00194',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00195',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00196',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 39,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00197',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 88.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00198',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 64,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00199',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00200',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00201',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 56.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00202',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00203',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00204',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00205',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00206',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00207',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00208',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00209',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00210',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 9.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00211',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 148.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00212',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 132.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00213',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 103,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00214',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00215',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00216',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00217',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 89.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00218',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 65.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00219',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00220',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00221',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 57.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00222',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00223',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00224',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00225',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00226',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00227',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00228',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00229',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00230',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 10.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00231',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00232',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 134,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00233',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 104.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00234',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00235',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00236',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00237',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 91.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00238',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 66.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00239',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00240',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 43.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00241',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 59.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00242',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00243',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00244',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00245',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00246',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00247',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00248',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00249',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00250',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 12.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00251',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00252',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 135.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00253',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 105.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00254',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00255',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00256',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00257',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 92.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00258',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 67.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00259',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 41,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00260',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00261',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 60.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00262',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00263',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00264',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00265',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00266',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00267',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00268',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00269',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00270',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 13.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00271',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00272',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 136.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00273',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 106.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00274',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00275',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00276',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 44,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00277',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 93.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00278',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 69,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00279',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00280',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00281',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 61.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00282',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00283',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00284',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00285',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 11.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00286',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00287',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00288',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00289',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00290',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 14.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00291',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 153.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00292',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 137.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00293',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 108,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00294',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00295',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00296',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00297',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 94.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00298',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 70.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00299',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00300',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00301',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 62.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00302',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00303',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00304',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00305',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00306',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00307',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00308',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00309',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00310',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 15.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00311',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 154.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00312',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 139,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00313',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 109.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00314',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00315',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00316',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00317',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 96.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00318',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 71.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00319',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00320',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 48.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00321',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 64.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00322',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00323',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00324',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00325',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00326',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00327',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00328',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00329',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00330',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 17.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00331',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 155.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00332',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 140.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00333',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 110.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00334',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00335',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00336',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00337',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 97.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00338',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 72.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00339',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 46,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00340',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00341',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00342',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00343',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 21.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00344',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00345',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00346',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00347',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00348',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00349',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00350',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 18.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00351',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 156.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00352',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 141.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00353',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 111.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00354',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00355',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00356',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 49,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00357',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 98.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00358',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 74,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00359',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00360',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00361',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00362',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 66.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00363',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00364',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00365',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00366',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00367',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00368',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00369',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00370',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00371',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 158.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00372',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 142.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00373',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 113,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00374',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00375',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00376',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00377',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 99.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00378',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 75.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00379',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00380',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00381',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00382',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 67.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00383',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00384',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00385',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00386',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00387',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00388',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00389',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00390',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 20.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00391',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 159.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00392',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 144,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00393',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 114.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00394',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 53.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00395',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00396',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00397',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 101.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00398',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 76.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00399',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 26,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00400',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00401',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 45.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00402',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 68.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00403',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00404',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00405',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00406',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00407',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00408',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00409',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00410',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00411',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 160.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00412',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00413',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 115.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00414',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00415',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 49.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00416',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00417',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 102.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00418',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00419',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00420',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00421',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00422',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 70,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00423',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 26.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00424',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00425',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00426',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00427',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00428',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00429',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00430',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00431',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 161.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00432',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00433',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 116.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00434',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00435',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00436',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00437',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 79.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00438',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00439',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00440',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00441',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00442',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 71.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00443',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00444',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00445',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00446',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00447',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00448',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00449',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00450',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00451',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 163.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00452',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 147.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00453',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 118,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00454',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00455',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00456',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00457',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 81.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00458',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00459',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00460',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00461',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00462',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 72.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00463',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00464',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00465',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00466',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00467',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00468',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00469',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00470',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 25.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00471',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 164.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00472',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00473',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 119.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00474',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 58.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00475',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00476',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00477',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 82.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00478',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00479',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 31,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00480',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00481',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 50.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00482',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 73.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00483',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00484',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00485',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00486',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00487',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00488',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00489',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00490',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00491',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 165.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00492',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00493',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 120.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00494',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00495',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00496',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00497',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 83.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00498',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 59,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00499',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00500',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00501',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00502',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00503',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00504',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00505',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00506',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00507',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00508',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00509',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 98.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00510',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00511',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 166.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00512',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00513',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 98,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00514',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00515',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00516',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00517',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 84.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00518',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 60.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00519',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00520',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00521',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 52.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00522',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00523',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00524',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00525',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00526',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00527',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00528',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00529',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 100,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00530',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00531',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 168.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00532',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 129,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00533',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 99.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00534',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00535',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00536',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00537',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 86.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00538',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 61.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00539',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00540',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00541',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 54.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00542',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00543',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00544',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00545',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00546',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00547',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00548',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00549',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 101.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00550',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 30.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00551',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00552',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 130.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00553',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 100.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00554',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00555',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00556',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00557',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 87.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00558',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 62.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00559',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 36,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00560',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00561',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 55.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00562',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00563',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00564',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00565',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00566',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00567',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00568',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00569',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 102.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00570',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 8.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00571',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00572',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 131.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00573',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 101.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00574',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00575',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00576',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 39,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00577',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 88.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00578',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 64,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00579',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00580',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00581',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 56.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00582',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00583',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00584',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00585',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00586',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00587',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00588',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00589',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00590',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 9.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00591',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 148.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00592',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 132.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00593',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 103,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00594',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00595',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00596',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00597',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 89.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00598',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 65.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00599',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00600',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00601',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 57.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00602',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00603',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00604',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00605',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00606',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00607',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00608',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00609',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00610',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 10.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00611',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00612',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 134,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00613',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 104.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00614',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00615',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00616',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00617',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 91.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00618',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 66.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00619',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00620',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 43.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00621',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 59.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00622',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00623',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00624',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00625',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00626',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00627',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00628',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00629',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00630',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 12.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00631',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00632',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 135.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00633',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 105.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00634',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00635',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00636',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00637',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 92.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00638',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 67.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00639',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 41,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00640',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00641',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 60.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00642',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00643',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00644',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00645',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00646',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00647',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00648',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00649',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00650',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 13.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00651',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00652',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 136.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00653',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 106.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00654',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00655',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00656',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 44,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00657',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 93.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00658',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 69,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00659',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00660',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00661',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 61.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00662',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00663',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00664',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00665',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 11.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00666',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00667',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00668',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00669',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00670',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 14.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00671',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 153.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00672',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 137.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00673',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 108,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00674',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00675',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00676',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00677',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 94.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00678',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 70.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00679',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00680',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00681',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 62.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00682',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00683',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00684',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00685',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00686',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00687',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00688',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00689',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00690',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 15.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00691',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 154.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00692',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 139,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00693',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 109.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00694',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00695',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00696',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00697',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 96.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00698',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 71.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00699',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00700',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 48.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00701',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 64.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00702',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00703',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00704',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00705',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00706',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00707',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00708',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00709',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00710',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 17.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00711',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 155.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00712',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 140.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00713',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 110.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00714',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00715',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00716',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00717',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 97.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00718',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 72.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00719',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 46,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00720',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00721',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00722',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00723',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 21.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00724',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00725',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00726',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00727',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00728',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00729',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00730',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 18.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00731',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 156.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00732',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 141.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00733',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 111.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00734',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00735',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00736',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 49,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00737',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 98.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00738',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 74,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00739',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00740',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00741',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00742',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 66.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00743',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00744',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00745',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00746',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00747',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00748',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00749',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00750',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00751',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 158.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00752',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 142.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00753',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 113,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00754',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00755',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00756',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00757',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 99.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00758',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 75.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00759',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00760',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00761',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00762',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 67.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00763',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00764',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00765',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00766',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00767',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00768',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00769',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00770',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 20.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00771',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 159.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00772',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 144,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00773',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 114.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00774',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 53.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00775',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00776',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00777',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 101.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00778',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 76.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00779',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 26,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00780',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00781',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 45.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00782',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 68.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00783',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00784',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00785',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00786',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00787',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00788',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00789',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00790',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00791',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 160.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00792',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00793',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 115.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00794',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00795',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 49.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00796',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00797',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 102.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00798',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00799',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00800',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00801',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00802',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 70,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00803',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 26.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00804',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00805',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00806',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00807',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00808',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00809',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00810',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00811',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 161.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00812',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00813',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 116.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00814',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00815',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00816',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00817',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 79.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00818',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00819',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00820',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00821',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00822',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 71.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00823',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00824',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00825',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00826',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00827',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00828',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00829',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00830',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00831',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 163.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00832',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 147.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00833',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 118,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00834',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00835',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00836',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00837',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 81.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00838',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00839',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00840',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00841',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00842',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 72.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00843',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00844',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00845',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00846',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00847',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00848',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00849',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00850',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 25.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00851',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 164.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00852',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00853',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 119.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00854',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 58.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00855',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00856',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00857',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 82.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00858',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00859',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 31,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00860',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00861',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 50.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00862',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 73.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00863',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00864',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00865',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00866',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00867',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00868',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00869',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00870',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00871',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 165.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00872',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00873',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 120.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00874',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00875',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00876',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00877',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 83.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00878',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 59,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00879',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00880',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00881',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00882',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00883',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00884',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00885',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00886',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00887',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00888',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00889',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 98.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00890',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00891',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 166.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00892',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00893',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 98,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00894',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00895',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00896',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00897',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 84.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00898',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 60.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00899',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00900',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00901',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 52.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00902',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00903',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00904',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00905',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00906',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00907',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00908',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00909',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 100,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00910',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00911',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 168.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00912',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 129,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00913',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 99.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00914',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00915',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00916',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00917',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 86.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00918',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 61.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00919',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00920',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00921',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 54.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00922',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00923',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00924',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00925',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00926',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00927',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00928',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00929',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 101.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00930',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 30.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00931',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00932',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 130.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00933',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 100.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00934',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00935',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00936',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00937',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 87.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00938',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 62.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00939',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 36,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00940',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00941',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 55.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00942',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00943',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00944',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00945',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00946',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00947',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00948',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00949',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 102.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00950',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 8.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00951',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00952',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 131.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00953',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 101.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00954',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00955',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00956',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 39,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00957',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 88.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00958',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 64,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00959',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00960',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00961',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 56.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00962',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00963',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00964',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00965',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00966',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00967',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00968',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00969',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00970',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 9.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00971',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 148.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00972',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 132.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00973',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 103,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00974',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00975',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00976',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00977',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 89.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00978',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 65.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00979',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00980',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00981',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 57.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00982',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-00983',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-00984',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-00985',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00986',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00987',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00988',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00989',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-00990',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 10.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-00991',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-00992',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 134,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-00993',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 104.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-00994',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-00995',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-00996',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-00997',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 91.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-00998',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 66.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-00999',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01000',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 43.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01001',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 59.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01002',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01003',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01004',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01005',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01006',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01007',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01008',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01009',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01010',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 12.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01011',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01012',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 135.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01013',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 105.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01014',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01015',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01016',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01017',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 92.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01018',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 67.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01019',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 41,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01020',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01021',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 60.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01022',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01023',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01024',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01025',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01026',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01027',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01028',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01029',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01030',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 13.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01031',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01032',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 136.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01033',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 106.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01034',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01035',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01036',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 44,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01037',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 93.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01038',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 69,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01039',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01040',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01041',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 61.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01042',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01043',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01044',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01045',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 11.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01046',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01047',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01048',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01049',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01050',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 14.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01051',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 153.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01052',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 137.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01053',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 108,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01054',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01055',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01056',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01057',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 94.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01058',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 70.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01059',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01060',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01061',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 62.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01062',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01063',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01064',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01065',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01066',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01067',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01068',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01069',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01070',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 15.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01071',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 154.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01072',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 139,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01073',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 109.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01074',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01075',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01076',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01077',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 96.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01078',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 71.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01079',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01080',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 48.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01081',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 64.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01082',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01083',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01084',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01085',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01086',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01087',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01088',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01089',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01090',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 17.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01091',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 155.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01092',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 140.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01093',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 110.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01094',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01095',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01096',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01097',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 97.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01098',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 72.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01099',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 46,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01100',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01101',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01102',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01103',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 21.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01104',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01105',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01106',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01107',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01108',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01109',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01110',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 18.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01111',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 156.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01112',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 141.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01113',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 111.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01114',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01115',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01116',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 49,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01117',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 98.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01118',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 74,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01119',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01120',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01121',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01122',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 66.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01123',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01124',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01125',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01126',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01127',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01128',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01129',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01130',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01131',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 158.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01132',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 142.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01133',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 113,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01134',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01135',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01136',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01137',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 99.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01138',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 75.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01139',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01140',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01141',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01142',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 67.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01143',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01144',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01145',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01146',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01147',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01148',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01149',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01150',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 20.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01151',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 159.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01152',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 144,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01153',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 114.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01154',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 53.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01155',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01156',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01157',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 101.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01158',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 76.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01159',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 26,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01160',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01161',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 45.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01162',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 68.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01163',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01164',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01165',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01166',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01167',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01168',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01169',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01170',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01171',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 160.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01172',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01173',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 115.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01174',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01175',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 49.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01176',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01177',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 102.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01178',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01179',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01180',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01181',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01182',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 70,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01183',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 26.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01184',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01185',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01186',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01187',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01188',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01189',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01190',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01191',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 161.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01192',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01193',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 116.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01194',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01195',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01196',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01197',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 79.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01198',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01199',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01200',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01201',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01202',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 71.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01203',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01204',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01205',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01206',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01207',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01208',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01209',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01210',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01211',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 163.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01212',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 147.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01213',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 118,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01214',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01215',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01216',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01217',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 81.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01218',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01219',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01220',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01221',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01222',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 72.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01223',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01224',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01225',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01226',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01227',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01228',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01229',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01230',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 25.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01231',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 164.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01232',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01233',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 119.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01234',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 58.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01235',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01236',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01237',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 82.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01238',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01239',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 31,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01240',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01241',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 50.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01242',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 73.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01243',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01244',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01245',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01246',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01247',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01248',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01249',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01250',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01251',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 165.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01252',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01253',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 120.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01254',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01255',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01256',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01257',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 83.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01258',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 59,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01259',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01260',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01261',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01262',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01263',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01264',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01265',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01266',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01267',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01268',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01269',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 98.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01270',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01271',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 166.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01272',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01273',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 98,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01274',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01275',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01276',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01277',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 84.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01278',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 60.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01279',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01280',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01281',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 52.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01282',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01283',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01284',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01285',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01286',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01287',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01288',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01289',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 100,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01290',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01291',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 168.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01292',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 129,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01293',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 99.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01294',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01295',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01296',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01297',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 86.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01298',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 61.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01299',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01300',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01301',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 54.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01302',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01303',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01304',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01305',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01306',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01307',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01308',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01309',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 101.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01310',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 30.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01311',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01312',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 130.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01313',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 100.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01314',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01315',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01316',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01317',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 87.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01318',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 62.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01319',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 36,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01320',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01321',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 55.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01322',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01323',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01324',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01325',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01326',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01327',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01328',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01329',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 102.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01330',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 8.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01331',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01332',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 131.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01333',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 101.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01334',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01335',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01336',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 39,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01337',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 88.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01338',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 64,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01339',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01340',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01341',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 56.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01342',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01343',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01344',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01345',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01346',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01347',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01348',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01349',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01350',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 9.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01351',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 148.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01352',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 132.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01353',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 103,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01354',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01355',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01356',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01357',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 89.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01358',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 65.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01359',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01360',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01361',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 57.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01362',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01363',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01364',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01365',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01366',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01367',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01368',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01369',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01370',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 10.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01371',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01372',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 134,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01373',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 104.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01374',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01375',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01376',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01377',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 91.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01378',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 66.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01379',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01380',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 43.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01381',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 59.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01382',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01383',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01384',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01385',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01386',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01387',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01388',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01389',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01390',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 12.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01391',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01392',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 135.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01393',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 105.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01394',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01395',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01396',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01397',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 92.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01398',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 67.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01399',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 41,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01400',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01401',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 60.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01402',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01403',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01404',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01405',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01406',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01407',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01408',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01409',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01410',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 13.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01411',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01412',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 136.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01413',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 106.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01414',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01415',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01416',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 44,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01417',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 93.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01418',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 69,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01419',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01420',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01421',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 61.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01422',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01423',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01424',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01425',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 11.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01426',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01427',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01428',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01429',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01430',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 14.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01431',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 153.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01432',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 137.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01433',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 108,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01434',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01435',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01436',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01437',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 94.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01438',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 70.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01439',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01440',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01441',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 62.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01442',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01443',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01444',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01445',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01446',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01447',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01448',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01449',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01450',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 15.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01451',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 154.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01452',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 139,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01453',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 109.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01454',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01455',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01456',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01457',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 96.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01458',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 71.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01459',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01460',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 48.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01461',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 64.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01462',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01463',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01464',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01465',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01466',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01467',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01468',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01469',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01470',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 17.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01471',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 155.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01472',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 140.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01473',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 110.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01474',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01475',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01476',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01477',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 97.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01478',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 72.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01479',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 46,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01480',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01481',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01482',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01483',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 21.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01484',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01485',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01486',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01487',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01488',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01489',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01490',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 18.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01491',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 156.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01492',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 141.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01493',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 111.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01494',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01495',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01496',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 49,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01497',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 98.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01498',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 74,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01499',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01500',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01501',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01502',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 66.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01503',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01504',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01505',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01506',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01507',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01508',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01509',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01510',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01511',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 158.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01512',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 142.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01513',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 113,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01514',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01515',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01516',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01517',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 99.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01518',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 75.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01519',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01520',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01521',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01522',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 67.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01523',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01524',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01525',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01526',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01527',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01528',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01529',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01530',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 20.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01531',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 159.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01532',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 144,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01533',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 114.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01534',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 53.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01535',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01536',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01537',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 101.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01538',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 76.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01539',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 26,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01540',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01541',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 45.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01542',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 68.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01543',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01544',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01545',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01546',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01547',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01548',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01549',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01550',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01551',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 160.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01552',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01553',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 115.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01554',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01555',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 49.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01556',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01557',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 102.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01558',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01559',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01560',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01561',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01562',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 70,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01563',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 26.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01564',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01565',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01566',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01567',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01568',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01569',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01570',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01571',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 161.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01572',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01573',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 116.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01574',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01575',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01576',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01577',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 79.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01578',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01579',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01580',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01581',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01582',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 71.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01583',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01584',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01585',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01586',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01587',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01588',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01589',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01590',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01591',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 163.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01592',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 147.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01593',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 118,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01594',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01595',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01596',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01597',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 81.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01598',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01599',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01600',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01601',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01602',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 72.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01603',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01604',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01605',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01606',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01607',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01608',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01609',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01610',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 25.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01611',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 164.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01612',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01613',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 119.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01614',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 58.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01615',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01616',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01617',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 82.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01618',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01619',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 31,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01620',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01621',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 50.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01622',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 73.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01623',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01624',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01625',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01626',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01627',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01628',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01629',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01630',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01631',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 165.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01632',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01633',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 120.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01634',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01635',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01636',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01637',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 83.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01638',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 59,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01639',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01640',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01641',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01642',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01643',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01644',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01645',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01646',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01647',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01648',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01649',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 98.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01650',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01651',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 166.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01652',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01653',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 98,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01654',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01655',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01656',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01657',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 84.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01658',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 60.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01659',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01660',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01661',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 52.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01662',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01663',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01664',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01665',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01666',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01667',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01668',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01669',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 100,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01670',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01671',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 168.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01672',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 129,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01673',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 99.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01674',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01675',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01676',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01677',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 86.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01678',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 61.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01679',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01680',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01681',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 54.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01682',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01683',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01684',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01685',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01686',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01687',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01688',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01689',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 101.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01690',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 30.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01691',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01692',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 130.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01693',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 100.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01694',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01695',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01696',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01697',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 87.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01698',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 62.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01699',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 36,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01700',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01701',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 55.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01702',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01703',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01704',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01705',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01706',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01707',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01708',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01709',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 102.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01710',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 8.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01711',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01712',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 131.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01713',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 101.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01714',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01715',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01716',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 39,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01717',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 88.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01718',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 64,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01719',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01720',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01721',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 56.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01722',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01723',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01724',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01725',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01726',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01727',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01728',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01729',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01730',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 9.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01731',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 148.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01732',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 132.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01733',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 103,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01734',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01735',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01736',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01737',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 89.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01738',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 65.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01739',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01740',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01741',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 57.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01742',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01743',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01744',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01745',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01746',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01747',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01748',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01749',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01750',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 10.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01751',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01752',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 134,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01753',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 104.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01754',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01755',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01756',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01757',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 91.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01758',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 66.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01759',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01760',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 43.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01761',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 59.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01762',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01763',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01764',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01765',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01766',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01767',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01768',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01769',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01770',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 12.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01771',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01772',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 135.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01773',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 105.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01774',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01775',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01776',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01777',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 92.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01778',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 67.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01779',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 41,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01780',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01781',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 60.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01782',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01783',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01784',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01785',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01786',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01787',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01788',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01789',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01790',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 13.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01791',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01792',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 136.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01793',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 106.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01794',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01795',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01796',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 44,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01797',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 93.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01798',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 69,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01799',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01800',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01801',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 61.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01802',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01803',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01804',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01805',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 11.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01806',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01807',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01808',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01809',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01810',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 14.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01811',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 153.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01812',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 137.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01813',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 108,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01814',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01815',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01816',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01817',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 94.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01818',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 70.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01819',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01820',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01821',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 62.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01822',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01823',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01824',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01825',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01826',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01827',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01828',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01829',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01830',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 15.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01831',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 154.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01832',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 139,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01833',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 109.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01834',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01835',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01836',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01837',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 96.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01838',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 71.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01839',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01840',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 48.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01841',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 64.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01842',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01843',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01844',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01845',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01846',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01847',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01848',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01849',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01850',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 17.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01851',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 155.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01852',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 140.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01853',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 110.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01854',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01855',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01856',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01857',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 97.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01858',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 72.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01859',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 46,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01860',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01861',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01862',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01863',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 21.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01864',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01865',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01866',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01867',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01868',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01869',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01870',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 18.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01871',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 156.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01872',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 141.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01873',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 111.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01874',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01875',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01876',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 49,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01877',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 98.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01878',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 74,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01879',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01880',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01881',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01882',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 66.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01883',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01884',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01885',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01886',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01887',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01888',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01889',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01890',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01891',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 158.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01892',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 142.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01893',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 113,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01894',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01895',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01896',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01897',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 99.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01898',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 75.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01899',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01900',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01901',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01902',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 67.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01903',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01904',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01905',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01906',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01907',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01908',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01909',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01910',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 20.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01911',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 159.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01912',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 144,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01913',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 114.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01914',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 53.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01915',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01916',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01917',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 101.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01918',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 76.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01919',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 26,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01920',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01921',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 45.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01922',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 68.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01923',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01924',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01925',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01926',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01927',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01928',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01929',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01930',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01931',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 160.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01932',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01933',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 115.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01934',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01935',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 49.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01936',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01937',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 102.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01938',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01939',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01940',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01941',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01942',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 70,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01943',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 26.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01944',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01945',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01946',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01947',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01948',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01949',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01950',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01951',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 161.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01952',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01953',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 116.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01954',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01955',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01956',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01957',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 79.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01958',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01959',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01960',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01961',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01962',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 71.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01963',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01964',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01965',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01966',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01967',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01968',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01969',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01970',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01971',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 163.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01972',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 147.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01973',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 118,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01974',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01975',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01976',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01977',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 81.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01978',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01979',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01980',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01981',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01982',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 72.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-01983',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-01984',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-01985',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01986',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01987',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01988',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01989',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-01990',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 25.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-01991',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 164.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-01992',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-01993',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 119.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-01994',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 58.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-01995',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-01996',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-01997',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 82.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-01998',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-01999',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 31,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02000',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02001',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 50.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02002',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 73.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02003',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02004',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02005',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02006',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02007',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02008',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02009',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02010',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02011',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 165.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02012',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02013',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 120.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02014',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02015',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02016',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02017',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 83.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02018',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 59,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02019',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02020',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02021',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02022',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02023',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02024',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02025',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02026',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02027',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02028',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02029',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 98.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02030',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02031',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 166.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02032',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02033',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 98,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02034',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02035',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02036',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02037',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 84.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02038',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 60.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02039',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02040',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02041',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 52.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02042',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02043',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02044',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02045',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02046',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02047',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02048',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02049',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 100,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02050',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02051',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 168.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02052',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 129,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02053',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 99.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02054',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02055',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02056',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02057',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 86.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02058',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 61.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02059',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02060',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02061',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 54.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02062',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02063',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02064',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02065',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02066',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02067',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02068',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02069',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 101.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02070',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 30.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02071',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02072',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 130.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02073',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 100.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02074',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02075',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02076',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02077',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 87.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02078',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 62.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02079',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 36,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02080',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02081',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 55.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02082',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02083',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02084',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02085',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02086',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02087',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02088',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02089',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 102.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02090',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 8.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02091',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02092',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 131.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02093',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 101.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02094',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02095',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02096',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 39,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02097',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 88.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02098',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 64,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02099',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02100',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02101',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 56.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02102',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02103',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02104',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02105',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02106',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02107',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02108',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02109',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02110',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 9.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02111',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 148.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02112',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 132.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02113',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 103,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02114',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02115',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02116',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02117',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 89.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02118',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 65.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02119',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02120',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02121',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 57.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02122',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02123',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02124',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02125',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02126',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02127',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02128',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02129',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02130',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 10.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02131',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02132',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 134,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02133',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 104.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02134',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02135',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02136',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02137',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 91.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02138',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 66.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02139',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02140',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 43.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02141',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 59.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02142',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02143',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02144',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02145',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02146',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02147',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02148',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02149',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02150',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 12.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02151',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02152',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 135.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02153',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 105.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02154',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02155',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02156',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02157',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 92.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02158',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 67.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02159',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 41,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02160',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02161',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 60.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02162',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02163',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02164',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02165',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02166',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02167',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02168',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02169',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02170',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 13.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02171',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02172',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 136.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02173',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 106.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02174',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02175',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02176',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 44,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02177',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 93.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02178',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 69,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02179',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02180',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02181',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 61.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02182',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02183',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02184',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02185',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 11.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02186',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02187',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02188',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02189',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02190',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 14.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02191',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 153.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02192',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 137.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02193',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 108,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02194',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02195',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02196',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02197',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 94.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02198',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 70.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02199',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02200',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02201',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 62.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02202',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02203',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02204',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02205',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02206',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02207',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02208',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02209',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02210',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 15.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02211',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 154.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02212',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 139,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02213',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 109.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02214',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02215',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02216',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02217',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 96.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02218',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 71.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02219',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02220',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 48.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02221',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 64.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02222',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02223',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02224',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02225',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02226',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02227',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02228',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02229',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02230',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 17.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02231',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 155.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02232',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 140.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02233',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 110.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02234',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02235',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02236',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02237',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 97.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02238',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 72.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02239',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 46,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02240',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02241',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02242',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02243',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 21.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02244',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02245',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02246',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02247',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02248',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02249',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02250',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 18.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02251',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 156.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02252',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 141.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02253',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 111.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02254',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02255',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02256',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 49,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02257',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 98.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02258',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 74,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02259',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02260',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02261',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02262',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 66.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02263',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02264',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02265',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02266',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02267',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02268',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02269',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02270',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02271',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 158.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02272',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 142.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02273',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 113,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02274',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02275',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02276',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02277',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 99.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02278',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 75.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02279',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02280',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02281',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02282',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 67.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02283',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02284',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02285',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02286',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02287',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02288',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02289',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02290',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 20.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02291',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 159.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02292',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 144,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02293',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 114.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02294',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 53.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02295',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02296',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02297',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 101.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02298',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 76.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02299',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 26,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02300',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02301',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 45.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02302',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 68.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02303',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02304',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02305',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02306',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02307',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02308',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02309',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02310',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02311',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 160.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02312',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02313',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 115.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02314',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02315',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 49.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02316',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02317',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 102.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02318',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02319',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02320',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02321',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02322',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 70,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02323',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 26.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02324',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02325',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02326',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02327',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02328',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02329',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02330',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02331',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 161.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02332',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02333',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 116.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02334',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02335',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02336',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02337',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 79.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02338',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02339',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02340',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02341',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02342',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 71.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02343',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02344',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02345',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02346',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02347',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02348',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02349',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02350',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02351',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 163.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02352',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 147.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02353',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 118,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02354',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02355',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02356',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02357',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 81.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02358',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02359',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02360',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02361',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02362',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 72.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02363',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02364',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02365',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02366',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02367',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02368',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02369',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02370',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 25.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02371',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 164.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02372',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02373',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 119.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02374',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 58.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02375',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02376',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02377',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 82.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02378',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02379',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 31,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02380',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02381',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 50.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02382',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 73.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02383',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02384',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02385',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02386',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02387',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02388',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02389',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02390',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02391',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 165.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02392',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02393',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 120.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02394',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02395',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02396',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02397',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 83.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02398',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 59,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02399',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02400',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02401',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02402',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02403',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02404',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02405',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02406',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02407',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02408',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02409',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 98.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02410',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02411',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 166.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02412',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02413',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 98,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02414',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02415',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02416',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02417',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 84.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02418',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 60.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02419',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02420',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02421',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 52.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02422',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02423',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02424',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02425',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02426',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02427',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02428',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02429',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 100,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02430',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02431',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 168.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02432',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 129,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02433',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 99.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02434',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02435',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02436',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02437',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 86.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02438',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 61.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02439',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02440',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02441',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 54.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02442',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02443',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02444',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02445',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02446',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02447',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02448',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02449',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 101.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02450',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 30.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02451',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02452',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 130.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02453',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 100.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02454',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02455',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02456',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02457',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 87.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02458',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 62.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02459',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 36,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02460',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02461',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 55.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02462',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02463',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02464',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02465',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02466',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02467',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02468',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02469',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 102.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02470',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 8.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02471',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02472',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 131.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02473',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 101.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02474',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02475',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02476',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 39,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02477',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 88.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02478',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 64,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02479',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02480',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02481',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 56.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02482',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02483',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02484',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02485',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02486',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02487',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02488',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02489',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02490',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 9.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02491',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 148.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02492',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 132.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02493',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 103,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02494',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02495',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02496',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02497',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 89.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02498',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 65.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02499',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02500',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02501',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 57.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02502',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02503',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02504',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02505',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02506',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02507',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02508',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02509',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02510',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 10.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02511',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02512',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 134,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02513',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 104.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02514',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02515',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02516',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02517',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 91.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02518',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 66.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02519',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02520',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 43.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02521',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 59.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02522',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02523',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02524',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02525',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02526',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02527',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02528',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02529',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02530',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 12.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02531',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02532',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 135.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02533',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 105.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02534',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02535',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02536',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02537',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 92.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02538',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 67.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02539',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 41,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02540',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02541',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 60.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02542',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02543',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02544',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02545',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02546',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02547',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02548',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02549',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02550',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 13.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02551',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02552',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 136.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02553',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 106.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02554',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02555',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02556',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 44,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02557',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 93.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02558',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 69,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02559',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02560',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02561',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 61.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02562',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02563',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02564',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02565',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 11.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02566',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02567',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02568',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02569',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02570',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 14.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02571',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 153.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02572',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 137.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02573',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 108,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02574',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02575',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02576',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02577',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 94.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02578',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 70.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02579',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02580',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02581',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 62.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02582',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02583',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02584',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02585',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02586',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02587',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02588',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02589',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02590',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 15.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02591',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 154.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02592',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 139,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02593',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 109.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02594',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02595',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02596',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02597',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 96.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02598',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 71.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02599',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02600',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 48.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02601',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 64.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02602',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02603',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02604',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02605',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02606',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02607',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02608',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02609',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02610',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 17.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02611',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 155.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02612',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 140.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02613',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 110.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02614',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02615',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02616',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02617',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 97.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02618',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 72.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02619',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 46,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02620',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02621',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02622',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02623',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 21.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02624',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02625',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02626',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02627',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02628',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02629',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02630',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 18.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02631',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 156.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02632',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 141.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02633',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 111.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02634',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02635',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02636',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 49,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02637',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 98.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02638',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 74,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02639',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02640',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02641',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02642',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 66.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02643',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02644',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02645',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02646',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02647',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02648',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02649',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02650',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02651',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 158.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02652',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 142.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02653',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 113,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02654',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02655',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02656',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02657',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 99.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02658',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 75.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02659',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02660',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02661',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02662',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 67.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02663',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02664',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02665',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02666',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02667',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02668',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02669',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02670',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 20.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02671',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 159.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02672',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 144,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02673',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 114.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02674',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 53.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02675',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02676',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02677',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 101.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02678',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 76.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02679',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 26,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02680',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02681',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 45.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02682',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 68.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02683',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02684',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02685',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02686',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02687',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02688',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02689',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02690',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02691',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 160.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02692',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02693',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 115.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02694',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02695',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 49.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02696',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02697',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 102.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02698',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02699',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02700',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02701',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02702',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 70,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02703',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 26.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02704',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02705',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02706',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02707',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02708',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02709',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02710',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02711',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 161.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02712',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02713',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 116.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02714',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02715',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02716',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02717',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 79.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02718',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02719',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02720',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02721',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02722',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 71.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02723',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02724',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02725',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02726',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02727',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02728',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02729',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02730',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02731',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 163.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02732',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 147.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02733',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 118,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02734',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02735',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02736',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02737',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 81.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02738',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02739',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02740',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02741',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02742',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 72.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02743',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02744',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02745',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02746',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02747',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02748',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02749',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02750',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 25.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02751',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 164.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02752',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02753',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 119.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02754',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 58.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02755',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02756',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02757',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 82.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02758',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02759',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 31,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02760',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02761',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 50.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02762',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 73.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02763',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02764',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02765',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02766',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02767',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02768',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02769',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02770',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02771',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 165.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02772',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02773',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 120.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02774',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02775',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02776',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02777',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 83.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02778',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 59,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02779',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02780',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02781',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02782',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02783',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02784',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02785',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02786',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02787',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02788',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02789',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 98.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02790',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02791',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 166.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02792',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02793',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 98,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02794',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02795',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02796',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02797',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 84.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02798',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 60.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02799',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02800',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02801',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 52.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02802',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02803',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02804',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02805',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02806',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02807',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02808',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02809',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 100,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02810',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02811',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 168.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02812',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 129,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02813',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 99.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02814',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02815',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02816',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02817',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 86.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02818',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 61.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02819',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02820',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02821',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 54.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02822',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02823',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02824',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02825',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02826',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02827',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02828',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02829',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 101.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02830',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 30.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02831',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02832',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 130.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02833',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 100.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02834',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02835',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02836',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02837',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 87.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02838',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 62.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02839',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 36,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02840',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02841',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 55.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02842',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02843',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02844',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02845',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02846',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02847',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02848',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02849',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 102.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02850',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 8.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02851',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02852',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 131.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02853',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 101.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02854',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02855',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02856',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 39,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02857',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 88.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02858',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 64,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02859',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02860',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02861',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 56.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02862',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02863',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02864',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02865',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02866',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02867',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02868',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02869',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02870',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 9.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02871',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 148.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02872',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 132.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02873',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 103,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02874',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02875',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02876',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02877',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 89.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02878',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 65.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02879',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02880',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02881',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 57.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02882',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02883',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02884',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02885',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02886',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02887',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02888',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02889',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02890',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 10.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02891',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02892',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 134,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02893',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 104.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02894',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02895',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02896',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02897',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 91.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02898',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 66.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02899',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02900',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 43.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02901',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 59.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02902',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02903',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02904',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02905',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02906',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02907',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02908',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02909',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02910',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 12.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02911',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02912',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 135.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02913',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 105.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02914',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02915',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02916',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02917',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 92.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02918',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 67.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02919',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 41,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02920',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02921',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 60.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02922',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02923',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02924',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02925',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02926',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02927',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02928',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02929',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02930',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 13.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02931',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02932',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 136.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02933',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 106.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02934',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02935',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02936',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 44,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02937',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 93.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02938',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 69,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02939',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02940',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02941',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 61.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02942',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02943',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02944',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02945',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 11.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02946',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02947',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02948',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02949',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02950',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 14.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02951',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 153.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02952',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 137.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02953',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 108,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02954',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02955',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02956',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02957',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 94.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02958',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 70.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02959',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02960',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02961',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 62.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02962',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02963',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02964',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02965',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02966',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02967',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02968',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02969',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02970',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 15.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02971',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 154.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02972',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 139,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02973',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 109.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02974',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02975',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02976',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02977',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 96.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02978',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 71.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02979',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02980',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 48.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02981',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 64.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02982',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-02983',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-02984',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-02985',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02986',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02987',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02988',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02989',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-02990',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 17.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-02991',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 155.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-02992',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 140.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-02993',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 110.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-02994',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-02995',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-02996',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-02997',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 97.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-02998',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 72.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-02999',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 46,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03000',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03001',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03002',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03003',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 21.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03004',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03005',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03006',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03007',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03008',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03009',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03010',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 18.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03011',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 156.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03012',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 141.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03013',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 111.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03014',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03015',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03016',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 49,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03017',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 98.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03018',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 74,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03019',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03020',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03021',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03022',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 66.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03023',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03024',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03025',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03026',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03027',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03028',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03029',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03030',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03031',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 158.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03032',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 142.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03033',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 113,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03034',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03035',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03036',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03037',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 99.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03038',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 75.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03039',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03040',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03041',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03042',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 67.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03043',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03044',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03045',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03046',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03047',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03048',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03049',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03050',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 20.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03051',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 159.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03052',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 144,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03053',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 114.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03054',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 53.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03055',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03056',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03057',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 101.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03058',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 76.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03059',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 26,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03060',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03061',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 45.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03062',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 68.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03063',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03064',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03065',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03066',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03067',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03068',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03069',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03070',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03071',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 160.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03072',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03073',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 115.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03074',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03075',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 49.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03076',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03077',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 102.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03078',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03079',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03080',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03081',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03082',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 70,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03083',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 26.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03084',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03085',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03086',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03087',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03088',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03089',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03090',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03091',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 161.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03092',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03093',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 116.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03094',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03095',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03096',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03097',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 79.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03098',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03099',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03100',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03101',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03102',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 71.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03103',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03104',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03105',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03106',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03107',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03108',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03109',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03110',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03111',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 163.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03112',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 147.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03113',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 118,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03114',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03115',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03116',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03117',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 81.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03118',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03119',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03120',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03121',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03122',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 72.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03123',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03124',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03125',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03126',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03127',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03128',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03129',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03130',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 25.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03131',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 164.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03132',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03133',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 119.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03134',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 58.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03135',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03136',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03137',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 82.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03138',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03139',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 31,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03140',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03141',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 50.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03142',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 73.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03143',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03144',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03145',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03146',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03147',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03148',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03149',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03150',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03151',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 165.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03152',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03153',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 120.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03154',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03155',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03156',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03157',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 83.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03158',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 59,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03159',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03160',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03161',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03162',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03163',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03164',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03165',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03166',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03167',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03168',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03169',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 98.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03170',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03171',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 166.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03172',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03173',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 98,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03174',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03175',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03176',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03177',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 84.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03178',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 60.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03179',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03180',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03181',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 52.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03182',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03183',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03184',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03185',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03186',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03187',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03188',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03189',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 100,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03190',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03191',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 168.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03192',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 129,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03193',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 99.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03194',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03195',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03196',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03197',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 86.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03198',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 61.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03199',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03200',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03201',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 54.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03202',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03203',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03204',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03205',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03206',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03207',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03208',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03209',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 101.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03210',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 30.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03211',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03212',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 130.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03213',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 100.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03214',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03215',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03216',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03217',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 87.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03218',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 62.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03219',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 36,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03220',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03221',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 55.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03222',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03223',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 34.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03224',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03225',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03226',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03227',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03228',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 96.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03229',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 102.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03230',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 8.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03231',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03232',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 131.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03233',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 101.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03234',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03235',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03236',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 39,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03237',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 88.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03238',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 64,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03239',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03240',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03241',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 56.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03242',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03243',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 36.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03244',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03245',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 30.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03246',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03247',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03248',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 97.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03249',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03250',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 9.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03251',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 148.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03252',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 132.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03253',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 103,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03254',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03255',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 37.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03256',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 40.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03257',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 89.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03258',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 65.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03259',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03260',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03261',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 57.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03262',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03263',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 37.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03264',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03265',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03266',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03267',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03268',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03269',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03270',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 10.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03271',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 149.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03272',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 134,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03273',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 104.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03274',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03275',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 38.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03276',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03277',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 91.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03278',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 66.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03279',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03280',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 43.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03281',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 59.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03282',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03283',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 38.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03284',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03285',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03286',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03287',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03288',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 76.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03289',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03290',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 12.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03291',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 150.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03292',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 135.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03293',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 105.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03294',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03295',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 39.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03296',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03297',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 92.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03298',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 67.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03299',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 41,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03300',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03301',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 60.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03302',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03303',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 39.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03304',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03305',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03306',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03307',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03308',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 77.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03309',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03310',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 13.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03311',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 151.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03312',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 136.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03313',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 106.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03314',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03315',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 41.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03316',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 44,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03317',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 93.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03318',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 69,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03319',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03320',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03321',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 61.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03322',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03323',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 41.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03324',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 35.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03325',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 11.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03326',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03327',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03328',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 78.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03329',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03330',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 14.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03331',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 153.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03332',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 137.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03333',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 108,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03334',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03335',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 42.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03336',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 45.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03337',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 94.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03338',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 70.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03339',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03340',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03341',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 62.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03342',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03343',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03344',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03345',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 12.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03346',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03347',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03348',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 80,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03349',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03350',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 15.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03351',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 154.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03352',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 139,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03353',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 109.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03354',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03355',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 43.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03356',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03357',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 96.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03358',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 71.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03359',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03360',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 48.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03361',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 64.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03362',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03363',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03364',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03365',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 14,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03366',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03367',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03368',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 81.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03369',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03370',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 17.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03371',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 155.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03372',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 140.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03373',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 110.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03374',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03375',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 44.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03376',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03377',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 97.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03378',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 72.75,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03379',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 46,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03380',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 49.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03381',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03382',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 65,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03383',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 21.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03384',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03385',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 15.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03386',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03387',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03388',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 82.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03389',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03390',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 18.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03391',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 156.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03392',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 141.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03393',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 111.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03394',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03395',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 46.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03396',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 49,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03397',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 98.65,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03398',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 74,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03399',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03400',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 51,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03401',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 42.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03402',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 66.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03403',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03404',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03405',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 16.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03406',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03407',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03408',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 83.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03409',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 90,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03410',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 19.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03411',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 158.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03412',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 142.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03413',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 113,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03414',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03415',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 47.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03416',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 50.25,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03417',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 99.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03418',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 75.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03419',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03420',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 28.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03421',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 44.15,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03422',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 67.5,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03423',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.55,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03424',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.9,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03425',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 17.75,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03426',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 32.3,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03427',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 22.95,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03428',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 85,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03429',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 91.25,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03430',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 20.9,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03431',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 159.35,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03432',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 144,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03433',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 114.25,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03434',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 53.9,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03435',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 48.65,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03436',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03437',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 101.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03438',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 76.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03439',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 26,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03440',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 29.75,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03441',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 45.4,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03442',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 68.75,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03443',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.8,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03444',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19.15,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03445',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 19,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03446',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 33.55,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03447',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 24.2,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03448',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 86.25,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03449',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 92.5,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03450',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 22.15,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03451',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 160.6,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03452',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 145.25,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03453',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 115.5,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03454',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.15,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03455',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 49.9,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03456',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.75,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03457',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 102.4,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03458',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03459',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 27.25,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03460',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 31,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03461',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 46.65,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03462',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 70,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03463',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 26.05,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03464',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.4,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03465',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 20.25,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03466',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 34.8,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03467',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 25.45,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03468',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 87.5,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03469',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 93.75,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03470',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 23.4,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03471',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 161.85,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03472',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 146.5,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03473',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 116.75,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03474',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.4,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03475',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 51.15,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03476',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 54,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03477',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 79.9,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03478',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 55.25,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03479',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 28.5,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03480',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 32.25,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03481',
    merchant: 'Village Grocer',
    branchState: 'Selangor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 47.9,
    keywords: [
      'village grocer',
      'organic',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03482',
    merchant: 'AEON Supermarket',
    branchState: 'Penang',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 71.25,
    keywords: [
      'aeon',
      'supermarket',
      'penang'
    ]
  },
  {
    skuId: 'MY-03483',
    merchant: '99 Speedmart',
    branchState: 'Johor',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 27.3,
    keywords: [
      '99 speedmart',
      'essentials',
      'johor'
    ]
  },
  {
    skuId: 'MY-03484',
    merchant: 'ZUS Coffee',
    branchState: 'Perak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.65,
    keywords: [
      'zus coffee',
      'latte',
      'perak'
    ]
  },
  {
    skuId: 'MY-03485',
    merchant: 'Tealive',
    branchState: 'Sabah',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 21.5,
    keywords: [
      'tealive',
      'milk tea',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03486',
    merchant: 'Oriental Kopi',
    branchState: 'Sarawak',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 36.05,
    keywords: [
      'oriental kopi',
      'polo bun',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03487',
    merchant: 'FamilyMart Malaysia',
    branchState: 'Melaka',
    category: 'Food & Dining',
    taxCode: 'SST-6',
    typicalPriceMYR: 26.7,
    keywords: [
      'familymart',
      'oden',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03488',
    merchant: 'PETRONAS Mesra',
    branchState: 'Negeri Sembilan',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 88.75,
    keywords: [
      'petronas',
      'ron95',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03489',
    merchant: 'Shell Malaysia',
    branchState: 'Pahang',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 95,
    keywords: [
      'shell',
      'fuel',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03490',
    merchant: 'Touch n Go RFID',
    branchState: 'Kuala Lumpur',
    category: 'Transportation',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 24.65,
    keywords: [
      'rfid',
      'highway toll',
      'kuala lumpur'
    ]
  },
  {
    skuId: 'MY-03491',
    merchant: 'Tenaga Nasional TNB',
    branchState: 'Selangor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 163.1,
    keywords: [
      'tnb',
      'electricity',
      'selangor'
    ]
  },
  {
    skuId: 'MY-03492',
    merchant: 'TM Unifi',
    branchState: 'Penang',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 147.75,
    keywords: [
      'unifi',
      'broadband',
      'penang'
    ]
  },
  {
    skuId: 'MY-03493',
    merchant: 'Maxis Postpaid',
    branchState: 'Johor',
    category: 'Bills & Utilities',
    taxCode: 'SST-8',
    typicalPriceMYR: 118,
    keywords: [
      'maxis',
      'telco',
      'johor'
    ]
  },
  {
    skuId: 'MY-03494',
    merchant: 'Watsons Malaysia',
    branchState: 'Perak',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 57.65,
    keywords: [
      'watsons',
      'personal care',
      'perak'
    ]
  },
  {
    skuId: 'MY-03495',
    merchant: 'Guardian Malaysia',
    branchState: 'Sabah',
    category: 'Health & Wellness',
    taxCode: 'SST-6',
    typicalPriceMYR: 52.4,
    keywords: [
      'guardian',
      'pharmacy',
      'sabah'
    ]
  },
  {
    skuId: 'MY-03496',
    merchant: 'MR.DIY',
    branchState: 'Sarawak',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 31.5,
    keywords: [
      'mr diy',
      'hardware',
      'sarawak'
    ]
  },
  {
    skuId: 'MY-03497',
    merchant: 'UNIQLO Malaysia',
    branchState: 'Melaka',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 81.15,
    keywords: [
      'uniqlo',
      'apparel',
      'melaka'
    ]
  },
  {
    skuId: 'MY-03498',
    merchant: 'Shopee Malaysia',
    branchState: 'Negeri Sembilan',
    category: 'Shopping',
    taxCode: 'SST-6',
    typicalPriceMYR: 56.5,
    keywords: [
      'shopee',
      'ecommerce',
      'negeri sembilan'
    ]
  },
  {
    skuId: 'MY-03499',
    merchant: 'GSC Cinemas',
    branchState: 'Pahang',
    category: 'Entertainment',
    taxCode: 'SST-6',
    typicalPriceMYR: 29.75,
    keywords: [
      'gsc',
      'cinema',
      'pahang'
    ]
  },
  {
    skuId: 'MY-03500',
    merchant: 'Jaya Grocer',
    branchState: 'Kuala Lumpur',
    category: 'Groceries',
    taxCode: 'EXEMPT',
    typicalPriceMYR: 33.5,
    keywords: [
      'jaya grocer',
      'fresh produce',
      'kuala lumpur'
    ]
  }
];
