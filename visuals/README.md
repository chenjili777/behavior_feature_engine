# Visuals

这里保存项目介绍图和可编辑源稿。

```text
行为埋点特征生成逻辑图.png     GitHub README 中引用的主图
行为埋点特征生成逻辑图.html    可编辑 HTML/CSS 源稿
render_logic_image.mjs          可选：把 HTML 渲染成 PNG
```

重新渲染图片需要 Node.js、Playwright 和可用的 Chrome/Chromium：

```bash
cd visuals
npm install playwright
node render_logic_image.mjs
```

如果本机 Chrome 不在默认路径，可传入：

```bash
CHROME_PATH=/path/to/chrome node render_logic_image.mjs
```

