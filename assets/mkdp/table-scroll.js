// 表格外包一层可横向滚动的容器，列数多时超出部分可以左右滑动而不是被裁掉。
(function () {
  function wrapTables() {
    document.querySelectorAll('.markdown-body table').forEach(function (table) {
      if (table.parentElement && table.parentElement.classList.contains('md-table-scroll')) return
      var wrapper = document.createElement('div')
      wrapper.className = 'md-table-scroll'
      table.replaceWith(wrapper)
      wrapper.appendChild(table)
    })
  }

  new MutationObserver(wrapTables).observe(document.body, { childList: true, subtree: true })
  wrapTables()
})()
