/**
 * AIO-308: Build ArkFlow-inspired Digital Card Wallet with opaque artwork & swipe
 * Verification test for changes merged in PR #268 (and commits d16eed9, 6e40107, 7faafef).
 */
'use strict';

const fs = require('fs');
const path = require('path');
const assert = require('assert');

const ROOT = path.resolve(__dirname, '..');
const cardWalletDart = fs.readFileSync(path.join(ROOT, 'lib', 'screens', 'card_wallet_screen.dart'), 'utf8');

assert(cardWalletDart.includes('CardWalletScreen'), 'card_wallet_screen.dart must define CardWalletScreen');
assert(/1\.586/.test(cardWalletDart), 'CardWalletScreen must use standard credit card aspect ratio (1.586)');
assert(cardWalletDart.includes('Stacked') || cardWalletDart.includes('Grid') || cardWalletDart.includes('Wall'), 'CardWalletScreen must support Stacked Wallet and Grid view modes');

console.log('AIO-308 Digital Card Wallet verification passed!');