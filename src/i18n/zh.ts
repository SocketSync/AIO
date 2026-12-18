import type { FinWiseTranslationDictionary } from './en';

export const zh: FinWiseTranslationDictionary = {
  common: {
    appName: 'FinWise',
    save: '保存',
    cancel: '取消',
    delete: '删除',
    edit: '编辑',
    retry: '重试',
    clear: '清除',
    refresh: '刷新',
    loading: '加载中...',
    active: '活跃',
    darkMode: '深色模式',
    lightMode: '浅色模式',
    exportJson: '导出财务数据 (JSON)'
  },
  nav: {
    home: '首页',
    goals: '目标',
    insights: '洞察',
    profile: '我的',
    transactions: '交易记录'
  },
  dashboard: {
    totalAvailableBalance: '可用总余额',
    income: '收入',
    expenses: '支出',
    quickServices: '快捷服务',
    canIBuyButton: '能买吗...?',
    recentTransactions: '最近交易',
    viewAll: '查看全部',
    monthlyBreakdown: '月度明细',
    searchPlaceholder: '按备注或商户搜索交易...',
    emptyTitle: '本月暂无交易记录',
    emptyCta: '记录第一笔交易'
  },
  transactions: {
    title: '交易记录',
    recordTransaction: '记一笔',
    editTransaction: '编辑交易',
    selectAccount: '选择账户',
    allCategories: '全部分类',
    allAccounts: '全部账户',
    clearFilters: '重置筛选',
    sortNewest: '最新优先',
    sortOldest: '最早优先',
    sortHighest: '金额从高到低',
    sortLowest: '金额从低到高',
    dateFutureError: '不允许选择未来的交易日期。'
  },
  receiptScanner: {
    title: '智能收据 AI',
    scanWithAi: 'AI 扫描收据',
    uploadReceipt: '上传收据',
    previewTitle: '收据预览',
    extractWithAi: 'AI 智能识别',
    retake: '重拍',
    reviewItems: '核对并编辑识别明细',
    syncToTotal: '同步至总金额'
  },
  goals: {
    financialSummary: '财务摘要',
    tabGoalsBudget: '目标与预算',
    tabBreakdownAi: '收支与 AI',
    monthlyBudgetLimit: '月度预算上限',
    savingsGoals: '储蓄目标',
    addGoal: '新增目标',
    deposit: '存入',
    emptyGoalsTitle: '暂无储蓄目标',
    presetEmergency: '应急备用金',
    presetTravel: '旅行基金',
    presetGadget: '新数码设备'
  },
  simulator: {
    canIBuyTitle: '这笔消费能买吗？',
    itemPriceLabel: '商品价格',
    itemNameOptional: '商品名称（可选）',
    safeToBuy: '可以放心买',
    buyWithAdjustment: '建议微调后购买',
    holdOff: '建议暂缓购买',
    logPurchaseNow: '立即记录此笔消费',
    advancedSimulator: '高级财务模拟器'
  },
  insights: {
    title: 'AI 财务助手',
    cashFlowForecast: '现金流预测',
    actualSurplus: '实际结余',
    aiForecast: 'AI 预测',
    behavioralDiagnostic: '消费行为诊断',
    setCategoryCap: '设置分类上限',
    capApplied: '已应用上限',
    noActiveGoal: '暂无进行中的储蓄目标',
    createGoal: '创建目标',
    askAssistant: '向 FinWise 助手提问',
    askPlaceholder: '询问 FinWise AI 关于您的收支情况...'
  },
  profile: {
    title: '个人资料与账户',
    personalDetails: '个人资料',
    accountCredentials: '账户凭证',
    securityPassword: '安全与密码',
    financialPreferences: '财务偏好',
    paymentWallets: '银行账户与电子钱包',
    softDarkMode: '护眼深色模式',
    aiSmartPreferences: 'AI 与智能偏好',
    accountActions: '账户操作',
    dangerZone: '危险操作区',
    savePhoto: '保存头像',
    logOut: '退出登录',
    demoReadOnly: '演示模式：共享演示账户的设置为只读状态。'
  }
};
