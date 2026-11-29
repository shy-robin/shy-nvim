// 点击预览页中的图片时全屏显示大图，点击任意位置或按 Esc 关闭。
// 被链接包裹的图片保持原有的链接行为；使用事件委托，兼容 socket 刷新后重新渲染的内容。
// 浏览器不允许 http 页面加载 file:// 图片，这里把它转换为插件自带的 /_local_image_ 路由。
(function () {
  var OVERLAY_ID = 'md-image-viewer'

  function localImageSrc(src) {
    if (src.indexOf('file://') !== 0) return null
    var path = decodeURIComponent(src.slice('file://'.length))
    return '/_local_image_' + encodeURIComponent(path)
  }

  function resolveSrc(src) {
    if (src.indexOf('/') === 0 && src.indexOf('/_local_image_') !== 0) {
      return '/_local_image_' + encodeURIComponent(src)
    }
    return localImageSrc(src) || src
  }

  function fixLocalImages() {
    document.querySelectorAll('.markdown-body img').forEach(function (image) {
      var src = image.getAttribute('src') || ''
      var local = localImageSrc(src)
      if (local) image.setAttribute('src', local)
    })
  }

  // ````carousel 代码块（每张图片之间用 <!-- slide --> 分隔）转换为逐张显示的图片列表
  function renderCarousels() {
    document.querySelectorAll('.markdown-body code.language-carousel').forEach(function (code) {
      var pre = code.closest('pre')
      if (!pre) return
      var box = document.createElement('div')
      box.className = 'md-carousel'
      code.textContent.split('\n').forEach(function (line) {
        var match = /!\[([^\]]*)\]\(([^)]+)\)/.exec(line)
        if (!match) return
        var figure = document.createElement('figure')
        var image = document.createElement('img')
        image.src = resolveSrc(match[2])
        image.alt = match[1]
        figure.appendChild(image)
        if (match[1]) {
          var caption = document.createElement('figcaption')
          caption.textContent = match[1]
          figure.appendChild(caption)
        }
        box.appendChild(figure)
      })
      pre.replaceWith(box)
    })
  }

  // markdown-it 会拒绝 file: 协议的链接和图片，它们会以原文留在页面文本中。
  // 这里直接扫描文本节点，把指向本机图片的 [文字](file://...) 或 ![文字](file://...) 替换成图片。
  var FILE_IMAGE = /!?\[([^\]]*)\]\((file:\/\/[^)\s]+)\)/g
  var IMAGE_EXT = /\.(png|jpe?g|gif|webp|svg)$/i

  function hasFileImage(text) {
    FILE_IMAGE.lastIndex = 0
    var match
    while ((match = FILE_IMAGE.exec(text))) {
      if (IMAGE_EXT.test(decodeURIComponent(match[2]))) return true
    }
    return false
  }

  function renderImageLinks() {
    var root = document.querySelector('.markdown-body')
    if (!root) return
    var walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT)
    var targets = []
    while (walker.nextNode()) {
      var node = walker.currentNode
      if (node.parentElement && node.parentElement.closest('pre, code')) continue
      if (hasFileImage(node.textContent)) targets.push(node)
    }
    targets.forEach(function (node) {
      var fragment = document.createDocumentFragment()
      var text = node.textContent
      var last = 0
      var match
      FILE_IMAGE.lastIndex = 0
      while ((match = FILE_IMAGE.exec(text))) {
        var url = match[2]
        if (!IMAGE_EXT.test(decodeURIComponent(url))) continue
        fragment.appendChild(document.createTextNode(text.slice(last, match.index)))
        var image = document.createElement('img')
        image.className = 'md-inline-image'
        image.src = resolveSrc(url)
        image.alt = match[1]
        fragment.appendChild(image)
        last = match.index + match[0].length
      }
      fragment.appendChild(document.createTextNode(text.slice(last)))
      node.parentNode.replaceChild(fragment, node)
    })
  }

  function enhance() {
    fixLocalImages()
    renderCarousels()
    renderImageLinks()
  }

  new MutationObserver(enhance).observe(document.body, { childList: true, subtree: true })
  enhance()

  function close() {
    var overlay = document.getElementById(OVERLAY_ID)
    if (overlay) overlay.remove()
    document.removeEventListener('keydown', onKey)
  }

  function onKey(event) {
    if (event.key === 'Escape') close()
  }

  function open(src, alt) {
    close()
    var overlay = document.createElement('div')
    overlay.id = OVERLAY_ID
    overlay.style.cssText =
      'position:fixed;inset:0;z-index:2000;display:flex;align-items:center;justify-content:center;' +
      'background:rgba(0,0,0,.85);cursor:zoom-out;padding:24px;box-sizing:border-box'

    var image = document.createElement('img')
    image.src = src
    image.alt = alt || ''
    image.style.cssText = 'max-width:100%;max-height:100%;object-fit:contain;border-radius:6px;box-shadow:0 8px 32px rgba(0,0,0,.4)'

    overlay.appendChild(image)
    overlay.addEventListener('click', close)
    document.body.appendChild(overlay)
    document.addEventListener('keydown', onKey)
  }

  document.addEventListener('click', function (event) {
    var image = event.target.closest && event.target.closest('.markdown-body img')
    if (!image || image.closest('a')) return
    if (!image.getAttribute('src')) return
    open(image.currentSrc || image.src, image.alt)
  }, true)
})()
