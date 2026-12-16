/**
 * Malaysian Merchant & Smart Categorization Knowledge Base
 * Powers offline & instant receipt categorization for FinWise.
 */

export type FinWiseExpenseCategory =
  | 'Food & Dining'
  | 'Groceries'
  | 'Transportation'
  | 'Shopping'
  | 'Bills & Utilities'
  | 'Health & Wellness'
  | 'Entertainment'
  | 'Education & Self-Care'
  | 'Other Expenses';

export interface MalaysianMerchantRule {
  id: string;
  name: string;
  category: FinWiseExpenseCategory;
  keywords: string[];
  typicalPaymentMethods?: string[];
  recurringLikely?: boolean;
}

export const MALAYSIAN_MERCHANTS: MalaysianMerchantRule[] = [
  // --- Groceries & Hypermarkets ---
  { id: 'jaya-grocer', name: 'Jaya Grocer', category: 'Groceries', keywords: ['jaya grocer', 'jayagrocer'] },
  { id: 'village-grocer', name: 'Village Grocer', category: 'Groceries', keywords: ['village grocer', 'villagegrocer'] },
  { id: 'aeon-supermarket', name: 'AEON Supermarket', category: 'Groceries', keywords: ['aeon', 'aeon big', 'aeon maxvalu', 'jusco'] },
  { id: 'lotuss', name: "Lotus's Malaysia", category: 'Groceries', keywords: ["lotus's", 'lotuss', 'tesco'] },
  { id: 'mydin', name: 'MYDIN', category: 'Groceries', keywords: ['mydin'] },
  { id: 'giant', name: 'Giant Hypermarket', category: 'Groceries', keywords: ['giant', 'gch retail'] },
  { id: '99-speedmart', name: '99 Speedmart', category: 'Groceries', keywords: ['99 speedmart', 'speedmart', '99speedmart'] },
  { id: 'kk-mart', name: 'KK Super Mart', category: 'Groceries', keywords: ['kk super mart', 'kk mart', 'kkmart'] },
  { id: 'nsk-trade-city', name: 'NSK Trade City', category: 'Groceries', keywords: ['nsk', 'nsk grocers'] },
  { id: 'mercato', name: 'Mercato', category: 'Groceries', keywords: ['mercato'] },
  { id: 'bens-independent', name: "Ben's Independent Grocer", category: 'Groceries', keywords: ["ben's independent", 'b.i.g.'] },
  { id: 'hero-market', name: 'HeroMarket', category: 'Groceries', keywords: ['heromarket', 'hero market'] },

  // --- Food & Dining / Coffee & Beverages ---
  { id: 'zus-coffee', name: 'ZUS Coffee', category: 'Food & Dining', keywords: ['zus coffee', 'zus espresso', 'zus'] },
  { id: 'kopi-kenangan', name: 'Kenangan Coffee', category: 'Food & Dining', keywords: ['kenangan coffee', 'kopi kenangan'] },
  { id: 'gigi-coffee', name: 'Gigi Coffee', category: 'Food & Dining', keywords: ['gigi coffee'] },
  { id: 'starbucks-my', name: 'Starbucks Malaysia', category: 'Food & Dining', keywords: ['starbucks', 'berjaya starbucks'] },
  { id: 'tealive', name: 'Tealive', category: 'Food & Dining', keywords: ['tealive', 'loob holding'] },
  { id: 'chagee', name: 'CHAGEE Malaysia', category: 'Food & Dining', keywords: ['chagee'] },
  { id: 'oriental-kopi', name: 'Oriental Kopi', category: 'Food & Dining', keywords: ['oriental kopi', 'huayang'] },
  { id: 'oldtown', name: 'OldTown White Coffee', category: 'Food & Dining', keywords: ['oldtown', 'old town white coffee'] },
  { id: 'mcdonalds-my', name: "McDonald's Malaysia", category: 'Food & Dining', keywords: ['mcdonald', 'gerbang alaf', 'mcd'] },
  { id: 'kfc-my', name: 'KFC Malaysia', category: 'Food & Dining', keywords: ['kfc', 'qsr stores'] },
  { id: 'familymart-my', name: 'FamilyMart Malaysia', category: 'Food & Dining', keywords: ['familymart', 'family mart', 'ql maxincome'] },
  { id: 'cu-mart', name: 'CU Mart', category: 'Food & Dining', keywords: ['cu mart', 'mynews cu'] },
  { id: 'grabfood', name: 'GrabFood', category: 'Food & Dining', keywords: ['grabfood', 'grab food'], typicalPaymentMethods: ['GrabPay', 'Maybank'] },
  { id: 'foodpanda', name: 'foodpanda', category: 'Food & Dining', keywords: ['foodpanda', 'delivery hero'] },
  { id: 'mamak-pelita', name: 'Nasi Kandar Pelita', category: 'Food & Dining', keywords: ['pelita', 'nasi kandar', 'mamak', 'kayus'] },
  { id: 'secret-recipe', name: 'Secret Recipe', category: 'Food & Dining', keywords: ['secret recipe'] },

  // --- Transportation, Fuel & Tolls ---
  { id: 'petronas', name: 'PETRONAS / Setel', category: 'Transportation', keywords: ['petronas', 'mesra', 'setel', 'ron95', 'ron97'], typicalPaymentMethods: ['Setel', 'TNG eWallet'] },
  { id: 'shell-my', name: 'Shell Malaysia', category: 'Transportation', keywords: ['shell', 'shell select'] },
  { id: 'petron', name: 'Petron Malaysia', category: 'Transportation', keywords: ['petron'] },
  { id: 'caltex', name: 'Caltex Malaysia', category: 'Transportation', keywords: ['caltex'] },
  { id: 'grab-ride', name: 'Grab Ride', category: 'Transportation', keywords: ['grab ride', 'grabcar', 'grab transport'], typicalPaymentMethods: ['GrabPay'] },
  { id: 'tng-rfid', name: 'Touch n Go RFID / Toll', category: 'Transportation', keywords: ['plus expressway', 'rfid', 'smarttag', 'tol ', 'toll', 'rapidkl', 'lrt', 'mrt', 'ktmb'], typicalPaymentMethods: ['TNG eWallet'] },
  { id: 'airasia', name: 'AirAsia', category: 'Transportation', keywords: ['airasia', 'air asia'] },

  // --- Bills, Telco & Utilities ---
  { id: 'tnb', name: 'Tenaga Nasional (TNB)', category: 'Bills & Utilities', keywords: ['tenaga nasional', 'tnb', 'mytnb'], recurringLikely: true },
  { id: 'air-selangor', name: 'Air Selangor', category: 'Bills & Utilities', keywords: ['air selangor', 'syabas', 'indah water', 'iwk'], recurringLikely: true },
  { id: 'unifi', name: 'TM Unifi', category: 'Bills & Utilities', keywords: ['unifi', 'telekom malaysia', 'tm fibre'], recurringLikely: true },
  { id: 'time-fibre', name: 'TIME Fibre Broadband', category: 'Bills & Utilities', keywords: ['time dotcom', 'time fibre', 'time internet'], recurringLikely: true },
  { id: 'maxis', name: 'Maxis / Hotlink', category: 'Bills & Utilities', keywords: ['maxis', 'hotlink'], recurringLikely: true },
  { id: 'celcomdigi', name: 'CelcomDigi', category: 'Bills & Utilities', keywords: ['celcom', 'digi', 'celcomdigi'], recurringLikely: true },
  { id: 'umobile', name: 'U Mobile', category: 'Bills & Utilities', keywords: ['u mobile', 'umobile'], recurringLikely: true },

  // --- Shopping & E-Commerce ---
  { id: 'shopee-my', name: 'Shopee Malaysia', category: 'Shopping', keywords: ['shopee', 'shopeepay'], typicalPaymentMethods: ['ShopeePay', 'Maybank'] },
  { id: 'lazada-my', name: 'Lazada Malaysia', category: 'Shopping', keywords: ['lazada'] },
  { id: 'mr-diy', name: 'MR.DIY', category: 'Shopping', keywords: ['mr diy', 'mr.diy', 'mrdiy'] },
  { id: 'uniqlo-my', name: 'UNIQLO Malaysia', category: 'Shopping', keywords: ['uniqlo'] },
  { id: 'padini', name: 'Padini / Brands Outlet', category: 'Shopping', keywords: ['padini', 'brands outlet', 'vincci'] },
  { id: 'jd-sports', name: 'JD Sports', category: 'Shopping', keywords: ['jd sports', 'nike', 'adidas', 'decathlon'] },
  { id: 'ikea-my', name: 'IKEA Malaysia', category: 'Shopping', keywords: ['ikea', 'ikanow'] },

  // --- Health & Wellness ---
  { id: 'watsons', name: 'Watsons Malaysia', category: 'Health & Wellness', keywords: ['watsons'] },
  { id: 'guardian', name: 'Guardian Malaysia', category: 'Health & Wellness', keywords: ['guardian'] },
  { id: 'caring-pharmacy', name: 'CARiNG Pharmacy', category: 'Health & Wellness', keywords: ['caring pharmacy', 'big pharmacy', 'alpro pharmacy'] },
  { id: 'klinik', name: 'Klinik / Medical Centre', category: 'Health & Wellness', keywords: ['klinik', 'clinic', 'hospital', 'sunway medical', 'pantai hospital', 'gleneagles'] },

  // --- Entertainment & Subscriptions ---
  { id: 'gsc', name: 'Golden Screen Cinemas (GSC)', category: 'Entertainment', keywords: ['gsc', 'golden screen', 'tgv cinemas', 'tgv'] },
  { id: 'netflix-my', name: 'Netflix', category: 'Entertainment', keywords: ['netflix'], recurringLikely: true },
  { id: 'spotify-my', name: 'Spotify', category: 'Entertainment', keywords: ['spotify'], recurringLikely: true },
  { id: 'youtube-premium', name: 'YouTube Premium', category: 'Entertainment', keywords: ['youtube premium', 'google play', 'apple.com/bill'], recurringLikely: true }
];

export function classifyMalaysianMerchant(rawText: string): MalaysianMerchantRule | null {
  const normalized = String(rawText || '').trim().toLowerCase();
  if (!normalized) return null;
  for (const rule of MALAYSIAN_MERCHANTS) {
    if (rule.keywords.some(kw => normalized.includes(kw))) {
      return rule;
    }
  }
  return null;
}

export function extractMerchantHints(rawText: string): FinWiseExpenseCategory[] {
  const normalized = String(rawText || '').trim().toLowerCase();
  if (!normalized) return [];
  const matches = new Set<FinWiseExpenseCategory>();
  for (const rule of MALAYSIAN_MERCHANTS) {
    if (rule.keywords.some(kw => normalized.includes(kw))) {
      matches.add(rule.category);
    }
  }
  return Array.from(matches);
}
