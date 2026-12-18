export interface FinWiseTranslationDictionary {
  common: {
    appName: string;
    save: string;
    cancel: string;
    delete: string;
    edit: string;
    retry: string;
    clear: string;
    refresh: string;
    loading: string;
    active: string;
    darkMode: string;
    lightMode: string;
    exportJson: string;
  };
  nav: {
    home: string;
    goals: string;
    insights: string;
    profile: string;
    transactions: string;
  };
  dashboard: {
    totalAvailableBalance: string;
    income: string;
    expenses: string;
    quickServices: string;
    canIBuyButton: string;
    recentTransactions: string;
    viewAll: string;
    monthlyBreakdown: string;
    searchPlaceholder: string;
    emptyTitle: string;
    emptyCta: string;
  };
  transactions: {
    title: string;
    recordTransaction: string;
    editTransaction: string;
    selectAccount: string;
    allCategories: string;
    allAccounts: string;
    clearFilters: string;
    sortNewest: string;
    sortOldest: string;
    sortHighest: string;
    sortLowest: string;
    dateFutureError: string;
  };
  receiptScanner: {
    title: string;
    scanWithAi: string;
    uploadReceipt: string;
    previewTitle: string;
    extractWithAi: string;
    retake: string;
    reviewItems: string;
    syncToTotal: string;
  };
  goals: {
    financialSummary: string;
    tabGoalsBudget: string;
    tabBreakdownAi: string;
    monthlyBudgetLimit: string;
    savingsGoals: string;
    addGoal: string;
    deposit: string;
    emptyGoalsTitle: string;
    presetEmergency: string;
    presetTravel: string;
    presetGadget: string;
  };
  simulator: {
    canIBuyTitle: string;
    itemPriceLabel: string;
    itemNameOptional: string;
    safeToBuy: string;
    buyWithAdjustment: string;
    holdOff: string;
    logPurchaseNow: string;
    advancedSimulator: string;
  };
  insights: {
    title: string;
    cashFlowForecast: string;
    actualSurplus: string;
    aiForecast: string;
    behavioralDiagnostic: string;
    setCategoryCap: string;
    capApplied: string;
    noActiveGoal: string;
    createGoal: string;
    askAssistant: string;
    askPlaceholder: string;
  };
  profile: {
    title: string;
    personalDetails: string;
    accountCredentials: string;
    securityPassword: string;
    financialPreferences: string;
    paymentWallets: string;
    softDarkMode: string;
    aiSmartPreferences: string;
    accountActions: string;
    dangerZone: string;
    savePhoto: string;
    logOut: string;
    demoReadOnly: string;
  };
}

export const en: FinWiseTranslationDictionary = {
  common: {
    appName: 'FinWise',
    save: 'Save',
    cancel: 'Cancel',
    delete: 'Delete',
    edit: 'Edit',
    retry: 'Retry',
    clear: 'Clear',
    refresh: 'Refresh',
    loading: 'Loading...',
    active: 'Active',
    darkMode: 'Dark Mode',
    lightMode: 'Light Mode',
    exportJson: 'Export Financial Data (JSON)'
  },
  nav: {
    home: 'Home',
    goals: 'Goals',
    insights: 'Insights',
    profile: 'Profile',
    transactions: 'Transactions'
  },
  dashboard: {
    totalAvailableBalance: 'Total Available Balance',
    income: 'Income',
    expenses: 'Expenses',
    quickServices: 'Quick Services',
    canIBuyButton: 'Can I buy...?',
    recentTransactions: 'Recent Transactions',
    viewAll: 'View all',
    monthlyBreakdown: 'Monthly Breakdown',
    searchPlaceholder: 'Search transactions by description...',
    emptyTitle: 'No transactions this month',
    emptyCta: 'Record First Transaction'
  },
  transactions: {
    title: 'Transactions',
    recordTransaction: 'Record Transaction',
    editTransaction: 'Edit Transaction',
    selectAccount: 'Select Account',
    allCategories: 'All Categories',
    allAccounts: 'All Accounts',
    clearFilters: 'Clear filters',
    sortNewest: 'Newest first',
    sortOldest: 'Oldest first',
    sortHighest: 'Highest amount',
    sortLowest: 'Lowest amount',
    dateFutureError: 'Future transaction dates are not allowed.'
  },
  receiptScanner: {
    title: 'Smart Receipt AI',
    scanWithAi: 'Scan Receipt with AI',
    uploadReceipt: 'Upload Receipt',
    previewTitle: 'Receipt Preview',
    extractWithAi: 'Extract with AI',
    retake: 'Retake',
    reviewItems: 'Review & Edit Scanned Items',
    syncToTotal: 'Sync to Total'
  },
  goals: {
    financialSummary: 'Financial Summary',
    tabGoalsBudget: 'Goals & Budget',
    tabBreakdownAi: 'Breakdown & AI',
    monthlyBudgetLimit: 'Monthly Budget Limit',
    savingsGoals: 'Savings Goals',
    addGoal: 'Add Goal',
    deposit: 'Deposit',
    emptyGoalsTitle: 'No savings goals yet',
    presetEmergency: 'Emergency Fund',
    presetTravel: 'Travel & Vacation',
    presetGadget: 'New Gadget'
  },
  simulator: {
    canIBuyTitle: 'Can I Buy This?',
    itemPriceLabel: 'Item Price',
    itemNameOptional: 'Item Name (optional)',
    safeToBuy: 'Safe to Buy',
    buyWithAdjustment: 'Buy with Adjustment',
    holdOff: 'Hold Off',
    logPurchaseNow: 'Log This Purchase Now',
    advancedSimulator: 'Advanced Simulator'
  },
  insights: {
    title: 'AI Financial Assistant',
    cashFlowForecast: 'Cash Flow Forecast',
    actualSurplus: 'Actual Surplus',
    aiForecast: 'AI Forecast',
    behavioralDiagnostic: 'Behavioral Diagnostic',
    setCategoryCap: 'Set Category Cap',
    capApplied: 'Cap Applied',
    noActiveGoal: 'No active savings goal yet',
    createGoal: 'Create Goal',
    askAssistant: 'Ask FinWise Assistant',
    askPlaceholder: 'Ask FinWise AI about your spending...'
  },
  profile: {
    title: 'User Profile & Account',
    personalDetails: 'Personal Details',
    accountCredentials: 'Account Credentials',
    securityPassword: 'Security & Password',
    financialPreferences: 'Financial Preferences',
    paymentWallets: 'Payment Accounts & Wallets',
    softDarkMode: 'Soft Dark Mode',
    aiSmartPreferences: 'AI & Smart Preferences',
    accountActions: 'Account Actions',
    dangerZone: 'Danger Zone',
    savePhoto: 'Save Photo',
    logOut: 'Log Out',
    demoReadOnly: 'Demo Mode: Settings are read-only on the shared demo account.'
  }
};
