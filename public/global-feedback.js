/**
 * FinWise - Global Loading & Error Feedback (HTML / Web Portal)
 * Self-contained, dependency-free IIFE exposing window.FWFeedback.
 * Mirrors lib/widgets/global_feedback.dart (Flutter) for dual-platform parity.
 */
(function () {
  'use strict';

  if (window.FWFeedback) return;

  var TOAST_MS = 4200;
  var MAX_TOASTS = 3;

  function el(tag, className, text) {
    var node = document.createElement(tag);
    if (className) node.className = className;
    if (text != null) node.textContent = text;
    return node;
  }

  function resolve(target) {
    if (!target) return null;
    if (typeof target === 'string') {
      return document.querySelector(target);
    }
    if (target.nodeType === 1) return target;
    if (target.nodeType === 9) return target.body || null;
    return null;
  }

  function symbol(name, className) {
    return el('span', 'material-symbols-outlined fw-symbol' + (className ? ' ' + className : ''), name);
  }

  function spinner(size) {
    return el('span', 'fw-spinner' + (size ? ' fw-spinner--' + size : ''));
  }

  function mapErrorMessage(error) {
    var raw = '';
    if (error && typeof error === 'object') {
      raw = error.message || error.error_description || error.description || error.error || '';
      if (!raw && typeof error.status === 'number') raw = 'HTTP ' + error.status;
      if (!raw && typeof error.code === 'string') raw = error.code;
    }
    if (!raw) raw = String(error == null ? '' : error);
    var msg = String(raw).toLowerCase();

    if (/network|offline|timeout|timed out|socket|connection|unreachable|fetch failed|internet|enotfound|no address/i.test(msg)) {
      return { type: 'network', title: "You're offline", message: 'Please check your internet connection and try again.', icon: 'wifi_off' };
    }
    if (/401|unauthorized|invalid_grant|session|expired|login required|not signed in/i.test(msg)) {
      return { type: 'unauthorized', title: 'Session expired', message: 'Please sign in again to continue.', icon: 'logout' };
    }
    if (/403|forbidden/i.test(msg)) {
      return { type: 'forbidden', title: 'Not authorized', message: "You don't have permission to perform this action.", icon: 'lock_outline' };
    }
    if (/404|not found/i.test(msg)) {
      return { type: 'notFound', title: 'Not found', message: 'The requested item could not be found.', icon: 'block' };
    }
    if (/500|502|503|504|server error|internal server/i.test(msg)) {
      return { type: 'serverError', title: 'Server error', message: 'Our servers are temporarily unavailable. Please try again later.', icon: 'cloud_off' };
    }
    return { type: 'generic', title: 'Something went wrong', message: 'Please try again.', icon: 'error_outline' };
  }

  function loadingMarkup(message, large) {
    var wrap = el('div', large ? 'fw-loading-page' : 'fw-loading-inline');
    wrap.setAttribute('role', 'status');
    wrap.setAttribute('aria-live', 'polite');
    wrap.appendChild(spinner(large ? 'lg' : 'sm'));
    if (message) wrap.appendChild(document.createTextNode(' ' + message));
    return wrap;
  }

  function pageLoading(message) {
    var host = el('div', 'fw-loading-page');
    var status = el('div');
    status.setAttribute('role', 'status');
    status.setAttribute('aria-live', 'polite');
    status.appendChild(spinner('lg'));
    if (message) status.appendChild(el('p', '', message));
    host.appendChild(status);
    document.body.appendChild(host);
    return host;
  }

  function blockingOverlay(message) {
    var host = el('div', 'fw-blocking-overlay');
    host.setAttribute('role', 'status');
    host.setAttribute('aria-live', 'polite');
    var card = el('div', 'fw-card');
    card.appendChild(spinner('lg'));
    if (message) card.appendChild(el('p', '', message));
    host.appendChild(card);
    document.body.appendChild(host);
    return host;
  }

  function hideNode(node) {
    if (node && node.parentNode) node.parentNode.removeChild(node);
  }

  function hideLoading(handleOrTarget) {
    if (!handleOrTarget) return;
    if (typeof handleOrTarget === 'function') return;
    if (handleOrTarget.hide && typeof handleOrTarget.hide === 'function') {
      handleOrTarget.hide();
      return;
    }
    var target = resolve(handleOrTarget);
    if (!target) return;
    var inline = target.querySelector(':scope > .fw-loading-inline, .fw-loading-inline');
    if (inline) hideNode(inline);
    var overlay = target.querySelector('.fw-blocking-overlay, .fw-loading-overlay');
    if (overlay) hideNode(overlay);
    if (target.classList && (target.classList.contains('fw-loading-inline') || target.classList.contains('fw-blocking-overlay') || target.classList.contains('fw-loading-overlay'))) {
      hideNode(target);
    }
  }

  function showLoading(target, options) {
    options = options || {};
    var host = resolve(target);
    if (!host) {
      var page = pageLoading(options.message || 'Loading...');
      return { hide: function () { hideNode(page); }, element: page };
    }
    var existing = host.querySelector('.fw-loading-inline');
    if (existing) hideNode(existing);
    var node = loadingMarkup(options.message || 'Loading...', false);
    if (host.classList && host.classList.contains('fw-loading-page')) {
      // A page host: replace its content with a compact loader.
      host.innerHTML = '';
      host.appendChild(node);
      return { hide: function () { hideNode(host); }, element: host };
    }
    host.innerHTML = '';
    host.appendChild(node);
    return { hide: function () { hideNode(node); }, element: node };
  }

  function showLoadingPage(options) {
    options = options || {};
    var page = pageLoading(options.message || 'Loading...');
    return { hide: function () { hideNode(page); }, element: page };
  }

  function showBlockingOverlay(options) {
    options = options || {};
    var overlay = blockingOverlay(options.message || 'Please wait...');
    return { hide: function () { hideNode(overlay); }, element: overlay };
  }

  function banner(message, onRetry, dismissible, icon, title) {
    var node = el('div', 'fw-error-banner');
    node.setAttribute('role', 'alert');
    node.appendChild(symbol(icon || 'error_outline', 'fw-icon'));
    var msg = el('span', 'fw-message');
    if (title) msg.appendChild(el('strong', '', title + ' '));
    msg.appendChild(document.createTextNode(message));
    node.appendChild(msg);
    if (typeof onRetry === 'function') {
      var retry = el('button', 'fw-retry', 'Retry');
      retry.type = 'button';
      retry.addEventListener('click', function () {
        if (typeof onRetry === 'function') onRetry();
      });
      node.appendChild(retry);
    }
    if (dismissible !== false) {
      var close = el('button', 'fw-dismiss', '\u2715');
      close.type = 'button';
      close.setAttribute('aria-label', 'Dismiss');
      close.addEventListener('click', function () { hideNode(node); });
      node.appendChild(close);
    }
    return node;
  }

  function showBanner(target, options) {
    options = options || {};
    var host = resolve(target) || document.body;
    var node = banner(options.message || 'Something went wrong.', options.onRetry, options.dismissible, options.icon);
    host.appendChild(node);
    return { hide: function () { hideNode(node); }, element: node };
  }

  function showError(container, options) {
    options = options || {};
    var info = options.title || options.message
      ? { title: options.title || 'Something went wrong', message: options.message || 'Please try again.' }
      : mapErrorMessage(options.error);
    if (options.icon) info.icon = options.icon;
    var host = resolve(container);
    var isPage = !host || host === document.body || (host.id === 'body');

    if (isPage) {
      var page = el('div', 'fw-error-page');
      page.setAttribute('role', 'alert');
      var card = el('div', 'fw-card');
      card.appendChild(symbol(info.icon || 'error_outline', 'fw-icon'));
      card.appendChild(el('h2', '', info.title));
      card.appendChild(el('p', '', info.message));
      if (typeof options.onRetry === 'function') {
        var retry = el('button', 'fw-retry', options.retryLabel || 'Retry');
        retry.type = 'button';
        retry.addEventListener('click', options.onRetry);
        card.appendChild(retry);
      }
      page.appendChild(card);
      document.body.appendChild(page);
      return { hide: function () { hideNode(page); }, element: page };
    }

    var node = banner(info.message, options.onRetry, options.dismissible, info.icon, options.title);
    host.appendChild(node);
    return { hide: function () { hideNode(node); }, element: node };
  }

  function showToast(options) {
    options = options || {};
    var type = options.type || 'info';
    var container = document.getElementById('fw-toast-container');
    if (!container) {
      container = el('div', 'fw-toast-container');
      container.id = 'fw-toast-container';
      container.setAttribute('aria-live', 'polite');
      container.setAttribute('aria-atomic', 'false');
      document.body.appendChild(container);
    }
    while (container.children.length >= MAX_TOASTS) hideNode(container.firstElementChild);

    var icons = { success: 'check_circle', error: 'error_outline', info: 'info_outline' };
    var node = el('div', 'fw-toast fw-toast--' + type);
    node.appendChild(symbol(icons[type] || 'info_outline', 'fw-icon'));
    node.appendChild(el('span', 'fw-message', options.message || ''));
    container.appendChild(node);

    var timer = setTimeout(function () { hideNode(node); }, TOAST_MS);
    node.addEventListener('click', function () {
      clearTimeout(timer);
      hideNode(node);
    });
    return { hide: function () { clearTimeout(timer); hideNode(node); }, element: node };
  }

  window.FWFeedback = {
    mapErrorMessage: mapErrorMessage,
    showLoading: showLoading,
    showLoadingPage: showLoadingPage,
    showBlockingOverlay: showBlockingOverlay,
    hideLoading: hideLoading,
    showError: showError,
    showBanner: showBanner,
    showToast: showToast,
    _hideNode: hideNode
  };
})();
