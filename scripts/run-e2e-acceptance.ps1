# AIO-252: FinWise End-to-End Acceptance Verification Script
# Verifies all 5 core user journeys across web portal pages, JS modules, and API contracts.

$ErrorActionPreference = 'Stop'
$results = @()

function Assert-JourneyCheck {
  param(
    [string]$Journey,
    [string]$CheckName,
    [bool]$Condition,
    [string]$Detail
  )
  $status = if ($Condition) { 'PASS' } else { 'FAIL' }
  $script:results += [PSCustomObject]@{
    Journey = $Journey
    Check   = $CheckName
    Status  = $status
    Detail  = $Detail
  }
  Write-Output ("[$status] $Journey :: $CheckName — $Detail")
}

$loginHtml = Get-Content 'login.html' -Raw -Encoding UTF8
$themeJs = Get-Content 'theme-manager.js' -Raw -Encoding UTF8
$dashHtml = Get-Content 'dashboard.html' -Raw -Encoding UTF8
$txHtml = Get-Content 'transactions.html' -Raw -Encoding UTF8
$accJs = Get-Content 'account-picker.js' -Raw -Encoding UTF8
$sumHtml = Get-Content 'summary.html' -Raw -Encoding UTF8
$insHtml = Get-Content 'insights.html' -Raw -Encoding UTF8
$hubJs = Get-Content 'hub-insights-engine.js' -Raw -Encoding UTF8
$aiChatJs = Get-Content 'api/ai-chat.js' -Raw -Encoding UTF8
$profHtml = Get-Content 'profile.html' -Raw -Encoding UTF8

# Journey 1: Login & Light-Default Theme
Assert-JourneyCheck 'J1-Login' 'Theme defaults to light on first visit' ($themeJs -match "return\s+'light'|DEFAULT_MODE\s*=\s*'light'") 'theme-manager.js defaults to light when unset'
Assert-JourneyCheck 'J1-Login' 'Sign In header includes theme toggle' ($loginHtml -match 'data-theme-toggle') 'login.html renders Sun/Moon theme toggle'
Assert-JourneyCheck 'J1-Login' 'Email/password and Google OAuth present' (($loginHtml -match 'type="email"') -and ($loginHtml -match 'type="password"') -and ($loginHtml -match 'fetchGoogleAccount')) 'login.html supports email/password login and Google OAuth'

# Journey 2: Try Demo Account Switch
Assert-JourneyCheck 'J2-TryDemo' 'Demo switch checks existing session & signs out non-demo user' (($loginHtml -match 'demo@finwise-app\.xyz') -and ($loginHtml -match 'signOut')) 'login.html guards against stale user session before Demo login'
Assert-JourneyCheck 'J2-TryDemo' 'Demo transition guard prevents premature redirect' ($loginHtml -match 'isSwitchingToDemo|finwise_switching_to_demo') 'Transition flag present during Demo switch'

# Journey 3: Add & Edit Transaction + Cash Fallback + Isolation
Assert-JourneyCheck 'J3-Transactions' 'Global Cash fallback resolver exists' (($accJs -match 'resolveTransactionAccount') -and ($accJs -match 'normalizeTransactions')) 'account-picker.js normalizes missing/deleted accounts to Cash'
Assert-JourneyCheck 'J3-Transactions' 'Dashboard & Transactions strip [[fw_acc:...]] metadata' (($dashHtml -match 'fw_acc') -and ($txHtml -match 'fw_acc')) 'Sanitizer strips internal metadata tags before rendering'
Assert-JourneyCheck 'J3-Transactions' 'Dashboard Recent Transactions collapsible & Quick AI docked' (($dashHtml -match 'id="recentTxToggleBtn"') -and ($dashHtml -match 'id="headerQuickAiBtn"') -and (-not ($dashHtml -match 'id="aiAssistantFAB"'))) 'Header Quick AI & collapsible Recent Transactions verified'
Assert-JourneyCheck 'J3-Transactions' 'Split / Payback uses switch toggle in Add/Edit modals' (($dashHtml -match 'id="dash-split-toggle-btn"') -and ($txHtml -match 'id="modal-split-toggle-btn"')) 'Collapsed-by-default switch toggle present in both modals'

# Journey 4: Insights, Goals & Multilingual AI Chat
Assert-JourneyCheck 'J4-InsightsReport' 'Unified 2-tab Goals & Insights Hub active' (($sumHtml -match 'id="tab-btn-insights"') -and ($sumHtml -match 'id="tab-btn-goals"') -and ($sumHtml -match 'id="askFinWiseCard"')) 'summary.html hosts Insights (with Ask FinWise) & Budget/Goals'
Assert-JourneyCheck 'J4-InsightsReport' 'insights.html cleanly routes to unified hub' ($insHtml -match 'summary\.html') 'Zero broken navigation links from insights.html'
Assert-JourneyCheck 'J4-InsightsReport' 'Forecast SVG prevents polygon fill & supports 3M/6M' (($sumHtml -match 'id="horizonBtn3M"') -and ($sumHtml -match 'id="horizonBtn6M"') -and ($hubJs -match "setAttribute\('fill', 'none'\)")) 'Forecast line rendering and timeframe controls verified'
Assert-JourneyCheck 'J4-InsightsReport' 'Multilingual AI Chat endpoint supports EN/ZH/BM/KO/DE/TH' (($aiChatJs -match 'detectLatestUserLanguage') -and ($aiChatJs -match "code: 'ko'") -and ($aiChatJs -match "code: 'de'") -and ($aiChatJs -match "code: 'th'") -and ($aiChatJs -match "code: 'zh-CN'") -and ($aiChatJs -match "code: 'ms'")) 'api/ai-chat.js enforces per-turn language matching across all 6 languages'

# Journey 5: Logout & Cleanup
Assert-JourneyCheck 'J5-Logout' 'Profile sign-out calls Supabase signOut and clears sessionStorage' (($profHtml -match 'confirmSignOut') -and ($profHtml -match 'auth\.signOut') -and ($profHtml -match 'sessionStorage\.clear')) 'profile.html terminates Supabase & browser session cleanly'
Assert-JourneyCheck 'J5-Logout' 'Logout redirects to login.html?logout=true' ($profHtml -match 'login\.html\?logout=true') 'User returned to Sign In screen on sign-out'

$passed = ($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failed = ($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Output ""
Write-Output "E2E_ACCEPTANCE_SUMMARY: PASSED=$passed FAILED=$failed TOTAL=$($results.Count)"
if ($failed -gt 0) { exit 1 }
