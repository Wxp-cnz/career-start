# Python 工程基础笔记

## 0. 日常命令

### 0.1 运行 Python 代码的三种方式

| 方式 | 命令 | 适用场景 |
|---|---|---|
| 文件 | `uv run python 脚本.py` | 日常开发。代码要保存、要提交、要复用 |
| 单行 | `uv run python -c "代码"` | 临时验证一两句，不落盘 |
| 交互式 | `uv run python` | 逐行试验、查看对象属性 |

```bash
uv run python practice/01-sum.py                     # 文件
uv run python -c "import pandas; print(pandas.__version__)"   # 单行
uv run python                                        # 交互式，退出用 exit() 或 Ctrl+D
```

`uv run` 每次自动定位 `.venv`，不依赖当前终端是否激活。直接敲 `python` 只在已 `activate` 或全局安装时可用。

**提示符区分运行环境：**

| 提示符 | 所在环境 | 接受什么 |
|---|---|---|
| `$` 或 `#` | shell（bash） | 只认命令，如 `cd`、`uv`、`git` |
| `>>>` | Python 解释器 | 只认 Python 代码 |

在 `$` 后面敲 `import pandas as pd` 会报 `command not found`；在 `>>>` 后面敲 `ls` 会报 `NameError`。**两者不能混用，判据就是提示符。**

### 0.2 提交代码

Git 的三段式：**工作区 → 暂存区 → 本地版本库 → 远程仓库**

| 命令 | 作用 |
|---|---|
| `git status` | 查看哪些文件被修改、哪些已暂存 |
| `git add 文件名` | 把指定文件放入暂存区 |
| `git commit -m "说明"` | 把暂存区内容保存为一个版本 |
| `git push` | 把本地提交推送到远程仓库 |
| `git log --oneline` | 查看提交历史，一行一条 |

一次完整提交：

```bash
git status                          # 先看改了什么
git add practice/04-palindrome.py   # 只暂存这个文件
git commit -m "feat(practice): 完成练习 4 判断回文"
git push
```

- 保存文件（Ctrl+S）不等于提交，只改动了工作区
- 优先 `git add 具体文件名`，避免 `git add .` 把无关文件一起提交
- 暂存错了用 `git restore --staged 文件名` 撤回

### 0.3 提交信息格式

`类型(范围): 说明`，类型用下列前缀：

| 前缀 | 用于 |
|---|---|
| `feat` | 新增功能或练习 |
| `fix` | 修复错误 |
| `docs` | 文档、笔记 |
| `refactor` | 重写实现但不改变行为 |
| `chore` | 环境、依赖、配置 |

### 0.4 网络与代理检查

推送失败、装包超时前，先确认网络是否通：

```bash
# 直连
curl -s -o /dev/null -w "%{http_code}\n" --max-time 10 https://github.com

# 走代理
curl -s -o /dev/null -w "%{http_code}\n" --max-time 10 -x http://127.0.0.1:7897 https://github.com
```

| 参数 | 作用 |
|---|---|
| `-s` | 静默，不显示进度条 |
| `-o /dev/null` | 丢弃响应正文 |
| `-w "%{http_code}\n"` | 只输出 HTTP 状态码 |
| `--max-time 10` | 10 秒超时 |
| `-x <地址>` | 通过指定代理访问 |

状态码判读：

| 输出 | 含义 |
|---|---|
| `200` | 连通 |
| `000` | 连接失败或超时（代理未开、节点不可用、目标不可达） |
| `407` | 代理要求认证 |

查看 Git 当前使用的代理：

```bash
git config --get http.proxy
```

临时关闭代理：`git config --global --unset http.proxy`；重新设置：`git config --global http.proxy http://127.0.0.1:7897`。

### 0.5 从空文件夹起一个项目

六步，从零到一个可提交、可复现的项目。

#### 步骤

| # | 命令 | 作用 | 完成后新增 |
|---|---|---|---|
| 1 | `mkdir 项目名` + `cd 项目名` | 建空目录并切换工作目录 | 一个空文件夹 |
| 2 | `uv init --bare` | 声明「这是一个 Python 项目」 | `pyproject.toml` |
| 3 | `uv add 包名` | 解析依赖 → 下载 → 装入 `.venv` → 记录 | `.venv/`、`uv.lock`，且 `pyproject.toml` 多出依赖行 |
| 4 | `uv run python -c "import 包名; print(包名.__version__)"` | 验证环境可用 | 无文件，仅屏幕输出 |
| 5 | 新建 `.gitignore` 并写入忽略规则 | 告诉 git 哪些文件不必跟踪 | `.gitignore` |
| 6 | `git init` → `git add .` → `git commit -m "..."` | 建立版本历史，留下可回退的存档点 | `.git/` |

第 1 步之后建议 `pwd` 确认位置，后续所有命令都作用于「当前工作目录」。

#### 第 5 步的 `.gitignore` 内容

```gitignore
__pycache__/
*.py[cod]
.pytest_cache/
.vscode/
.idea/
```

`.venv/` 不必写：`venv` 与 `uv` 在创建虚拟环境时会自动生成 `.venv/.gitignore`，内容为 `*`，即该目录下所有文件都不被 git 看见。

`.gitignore` 是给未来准备的：上述文件在还没产生时，写入规则也不会让 `git status` 有任何变化。

#### 第 6 步的细节

```bash
git init                        # 建立空仓库，尚无任何版本
git status                      # 确认待提交的文件恰好是该提交的那些
git add .                       # 放入暂存区
git commit -m "chore: 初始化项目"
git branch -M main             # 可选：分支名统一为 main
git log --oneline              # 确认历史
```

`git init` 与 `git add` 都不产生可见文件，它们改动的是 `.git/` 内的数据。`add` 不是复制文件，而是把内容记入暂存区。

#### 最终得到

| 产物 | 内容 | 是否提交 |
|---|---|---|
| `pyproject.toml` | 依赖声明 | 是 |
| `uv.lock` | 精确版本 | 是 |
| `.gitignore` | 忽略规则 | 是 |
| `.git/` | 全部版本历史，自动生成 | — |
| `.venv/` | 装好的库，可由前两者重建 | 否 |

#### 常见坑

| 现象 | 原因 | 处理 |
|---|---|---|
| `ls` 看不到 `.venv` | 以 `.` 开头的文件是隐藏文件 | `ls -a` |
| 把文件内容敲进终端，报 `No such file or directory` | 终端只执行命令，不接收文件内容 | 用编辑器写，或 `echo "内容" > 文件` |
| 跨项目后报 `VIRTUAL_ENV ... does not match` | `activate` 绑定终端窗口，不绑定目录，切目录后仍然生效 | `deactivate`；日常改用 `uv run` |
| 误把 `__pycache__` 等提交了 | 提交前未写 `.gitignore` | `git rm --cached 文件名` 后再提交（文件保留在磁盘） |

`>` 是覆盖写入，`>>` 是追加写入。建文件用 `>`，后续补内容用 `>>`。

### 0.6 需要形成肌肉记忆的命令

命令的通用结构是 **工具 + 动词 + 对象**（`uv add requests`、`git commit -m "..."`），记住动词即可，具体参数用 `--help` 查。

必须闭眼能敲的只有三条：

| 命令 | 理由 |
|---|---|
| `uv run python 文件.py` | 最常用；漏掉 `uv run` 会误用全局环境 |
| `uv add 包名` | 每次装包都用，且同时改动三个位置 |
| `git add` → `git commit` → `git push` | 每次收工的动作，三条连成一组 |

其余命令（`uv init`、`uv sync`、`uv remove`、`git log`、`git rm --cached` 等）用到时查笔记或 `--help`，不必背。

### 0.7 重命名文件（git mv）

```bash
git mv 旧路径 新路径
```

等价于 `mv 旧 新` + `git add 新` + `git rm 旧` 三个动作，一步完成。

目的在于让 git 把这次变更识别为**重命名**（状态 `R`），而不是「删掉一个文件、又新增一个」，历史因此保持连续。

- `git log --follow 文件名` 可以跨过改名继续追溯之前的历史
- 先手动 `mv` 再 `git add` 也能被识别——git 是在比较提交时按内容相似度推断重命名的，但容易漏掉移除旧文件这一步，`git mv` 更稳妥
- 若改名同时大幅改写内容，相似度低于阈值（默认 50%）时会显示为删除 + 新增

### 0.8 内容归属：什么内容放什么地方

这是最容易反复出错的一类问题，根源是「命令」和「文件内容」长得像，但去向完全不同。

| 内容类型 | 放在哪 | 怎么执行 |
|---|---|---|
| 命令（`cd`、`ls`、`uv`、`git`、`mysql`） | 终端 | 直接敲，回车即执行 |
| Python 代码（`import`、`def`、`print`） | `.py` 文件 | `uv run python 文件.py` |
| SQL 语句（`SELECT`、`CREATE`、`INSERT`） | `.sql` 文件 | `mysql ... < 文件.sql` |
| 忽略规则（`.venv/`、`*.pyc`） | `.gitignore` | git 自动读取 |
| 依赖声明 | `pyproject.toml` | uv 自动读取 |

**判断方法：文件内容应当能被某个程序直接读懂。**

- `.gitignore` 里只该有一行行的路径模式。出现 `>`、`printf`、`export` 就是命令混进来了
- `.sql` 里只该有 SQL 语句。出现 `mysql -u root ... -e` 就是命令行混进来了
- `.py` 里只该有 Python 代码。出现 `cd`、`git`、`$` 就是 shell 命令混进来了

反向验算同样有效：**把文件内容粘回终端能直接跑，说明那是命令，放错了地方。**

三类典型错误及后果：

| 错误 | 现象 |
|---|---|
| 文件内容敲进终端 | `command not found` 或 bash 语法错误（`(` `>` 等被当成 shell 语法） |
| 命令写进 `.sql` 文件 | `ERROR 1064 ... near 'mysql -u root'` |
| 命令写进 `.gitignore` | 忽略规则失效，`.venv/` 里数千文件出现在待提交列表 |

**`.venv/`、`.git/`、`node_modules/` 这类工具生成的目录一律不手改。** 内容会被工具覆盖，改坏了会让 git 行为异常。VS Code 搜索结果里会出现这些目录的同名文件（如 `.venv/.gitignore`），**新建文件时用侧边栏在项目根目录右键新建，不要通过搜索结果打开**。

### 0.9 用 VS Code 打开另一个文件夹

VS Code 的窗口与文件夹是绑定的，一个窗口只显示一个文件夹。项目在别的目录时，侧边栏里看不到它。

```bash
code -n C:/Users/deyxw/Documents/另一个项目
```

`-n` 表示新窗口，原窗口不受影响，两个项目可以同时开着。

菜单方式：`Ctrl+K` 松开后按 `Ctrl+O`，或 `File` → `Open Folder...`。

打开后确认：窗口标题、侧边栏内容、状态栏最左侧路径，三处都应是新项目。

## 1. 运行环境

### 1.1 环境的三要素

1. **解释器**：`python.exe`，逐行执行 `.py` 文件
2. **第三方库**：被 import 的包，实际是磁盘上的目录
3. **路径设置**：告诉系统解释器与库在哪里，核心是 `PATH`

### 1.2 PATH

敲下命令后，系统按 `PATH` 中列出的目录**从上到下依次查找**同名可执行文件，命中第一个即执行。

- **顺序决定结果**：靠前的目录优先
- **修改 PATH 后必须重开终端**：已打开的终端持有启动时的 PATH 副本
- `command not found` 的三个原因：没装、所在目录不在 PATH、终端开在修改之前

### 1.3 虚拟环境

**问题**：第三方库默认装入全局 `site-packages`，同名库只能存在一个版本，多项目互相覆盖。

**方案**：每个项目一个独立的库目录（`.venv`）。

**实现**：不是复制整个 Python。`.venv` 内只含：

- `Scripts/python.exe`：启动器
- `Lib/site-packages/`：本项目安装的库
- `pyvenv.cfg`：指向真正的解释器，并声明是否使用全局库

```ini
home = <Python 安装目录>                 # 标准库来源
include-system-site-packages = false     # 不使用全局 site-packages
version_info = 3.13.11
```

### 1.4 uv

uv 用三个文件固定依赖状态，使环境可复现：

| 文件 | 内容 | 提交 Git |
|---|---|---|
| `pyproject.toml` | 依赖声明（版本范围） | 是 |
| `uv.lock` | 实际解析出的精确版本 | 是 |
| `.venv/` | 真实的库文件 | 否，可由前两者重建 |

```bash
uv init --bare                              # 生成 pyproject.toml
uv venv --python <解释器路径>                # 创建 .venv
uv add <包名>                               # 装包，同时更新 toml、lock、.venv
uv remove <包名>                            # 卸载，同上
uv sync                                     # 按 lock 还原 .venv
uv run python file.py                       # 在虚拟环境中执行，无需激活
```

注意：机器上有多个 Python 时，`uv venv` 需用 `--python` 显式指定，否则会选用它自行发现的解释器。

### 1.5 activate

`activate`（bash）、`activate.bat`（cmd）、`Activate.ps1`（PowerShell）的作用：**把 `.venv/Scripts` 插入当前终端的 PATH 最前面**，使后续 `python`、`pip` 指向虚拟环境。

```bash
source .venv/Scripts/activate   # bash 必须用 source
deactivate                      # 退出
```

- 必须 `source`：需要修改**当前** shell 的环境变量，直接执行只在子进程中生效
- 只影响当前终端窗口，不改系统设置
- 激活后提示符会显示环境名
- 用 `uv run` 时不需要激活

## 2. 调试

### 2.1 traceback 的结构

Python 报错输出的调用栈，**从下往上读**：

```
Traceback (most recent call last):
  File "app.py", line 12, in <module>
    result = compute(data)
  File "app.py", line 5, in compute
    return total / count
           ^^^^^
NameError: name 'total' is not defined
```

| 顺序 | 位置 | 得到的信息 |
|---|---|---|
| 1 | 最后一行 | 错误类型与原因 |
| 2 | 最靠下的 `File` 行 | 出错的具体位置（更靠上的 `File` 行是调用者） |
| 3 | 该行被 `^^^^^` 标注的变量 | 哪个名字、类型或下标有问题 |

`most recent call last` 意为「越往下越内层」，最下面的 `File` 行即错误发生处。

### 2.2 常见错误类型

| 错误 | 含义 | 常见原因 |
|---|---|---|
| `NameError` | 名字未定义 | 拼写错误；变量未赋值；缺少 `import` |
| `TypeError` | 类型不匹配 | 字符串与数字相加；对 `None` 运算；参数个数不符 |
| `IndexError` | 下标越界 | 下标 ≥ `len()`；空序列取下标 |
| `KeyError` | 字典键不存在 | 访问未写入的键 |
| `AttributeError` | 对象无此属性 | 导入方式错误；方法名拼写错误 |
| `ValueError` | 值不合法 | 类型正确但内容不合法，如 `int("abc")` |
| `IndentationError` | 缩进错误 | 空格与 Tab 混用；缩进层级不符 |
| `SyntaxError` | 语法错误 | 缺少冒号或括号；引号未闭合 |

`IndentationError` 是 `SyntaxError` 的子类。

**导入导致 `AttributeError` 的典型情况**：

```python
from random import random    # 导入的是函数 random
random.randint(1, 10)        # AttributeError：函数没有 randint 属性

import random                # 正确：导入模块
random.randint(1, 10)
```

### 2.3 断点调试

在代码中插入 `breakpoint()`，执行到该行时暂停并进入 pdb。

| 命令 | 作用 |
|---|---|
| `p 表达式` | 打印变量或表达式的值 |
| `n` | 执行下一行（不进入函数） |
| `s` | 执行下一行（进入函数） |
| `l` | 显示当前位置附近的源码 |
| `c` | 继续执行至结束 |
| `q` | 退出调试器，程序终止 |

- pdb 提示符为 `(Pdb)`，其下**只输入单字母命令**，不带路径或参数
- 退出后在普通终端重新运行，才会执行修改后的代码
- 与 `print` 相比：不必修改源码、可查看全部变量、可逐行观察执行流程
- 调试结束后应删除 `breakpoint()`

### 2.4 排错流程

```
1. 复现：稳定得到同一个错误
2. 定位：读 traceback，确定类型、位置、变量
3. 假设：明确指出「第几行的哪个变量有问题，原因是……」
4. 验证：用 breakpoint() 或 print 确认假设
5. 修改：一次只改一处
6. 重跑：错误变化说明方向正确；错误不变则假设有误，回到第 3 步
```

**修好不等于修对**：能运行之后，还需检查是否依赖特定数据。例如取列表最大值应写 `max(data)`，而非 `data[3]`——后者换一组数据即失效。

### 2.5 不报错的错误

程序正常退出、没有 traceback，只能通过比对预期输出来发现。

**`None` 的来源**：函数没有 `return` 时返回 `None`。输出里出现 `None`，通常是调用方式与函数写法不匹配。

| 函数写法 | 正确调用 | 错误调用及现象 |
|---|---|---|
| 有 `return 结果`，自身不打印 | `print(f(x))` | `f(x)` —— 无任何输出 |
| 自身 `print`，无返回值 | `f(x)` | `print(f(x))` —— 多一行 `None` |

判断口诀：**函数尾部有 `return` → 外层加 `print`；函数自己 `print` → 外层不要再包 `print`。** 看到 `None` 的第一反应，是去看被调用的函数有没有 `return`。

另外两处同样产出 `None` 的地方：

- `print()` 自身返回 `None`，所以 `x = print("a")` 之后 `x` 是 `None`
- 原地修改的方法返回 `None`：`list.sort()`、`list.append()`、`list.reverse()`。写 `arr = arr.sort()` 会让 `arr` 变成 `None`；正确写法是单独一行 `arr.sort()`，需要新列表时用 `sorted(arr)`

**off-by-one（差一错误）**：循环次数与目标数量相差 1，是最常见的逻辑错误类型。两种循环的心算方式不同：

- `while len(a) < n`：`n` 是**循环结束后的元素个数**。`while len(a) < 20` 得到 20 个。
- `for _ in range(start, n)`：循环 **`n - start` 次**，`i` 取 `start` 到 `n-1`。

当循环次数不易心算时，优先选能直接表达目标状态的 `while` 写法，减少换算环节。

## 3. 语言机制

### 3.1 循环变量：`i` 与 `_`

`for i in range(n)` 与 `for _ in range(n)` **功能完全相同**，`range` 生成的整数序列一样，循环次数也一样。区别只在命名约定：

| 写法 | 含义 | 典型场景 |
|---|---|---|
| `for i in range(n)` | 循环体内要使用这个整数 | 索引访问 `arr[i]`、需要知道当前是第几轮 |
| `for _ in range(n)` | 只需要重复 n 次，不关心当前值 | 单纯重复一个动作 |

`_` 不是关键字，是普通变量名，约定表示「这个值不使用」。读代码的人看到 `_` 就知道循环体不依赖当前计数。

补充：

- 元组解包中 `_` 同样作占位：`x, _ = (1, 2)` 只取第一个
- 交互式解释器（REPL）里 `_` 默认保存上一条表达式的结果，脚本中没有这个行为
- 循环体内要打印「第几次」，就必须用有意义的变量名，不能写 `_`

### 3.2 元组解包与求值顺序

```python
a, b = 1, 1
a, b = b, a + b      # 正确
```

执行分两步：**右边先整体求值成一个元组，再解包赋给左边。**

```python
temp = (b, a + b)    # 此刻 a、b 仍是旧值
a = temp[0]
b = temp[1]
```

所以 `a` 的新值不会影响 `a + b` 的计算。拆成两条语句就会顺序错乱：

```python
a = b            # a 已被覆盖，旧值丢失
b = a + b        # 用的是新的 a，结果错误
```

要点：

- 右边可以是任意可迭代对象：`a, b = [1, 2]`、`c1, c2 = "xy"`
- 左右数量必须一致，否则抛 `ValueError`
- 交换变量不必借临时变量：`a, b = b, a` 就是同一机制的直接应用

### 3.3 `*` 解包

`*` 的作用是「把一个可迭代对象拆成独立的元素」。出现位置不同，效果不同：

| 位置 | 写法 | 作用 |
|---|---|---|
| 函数调用 | `f(*nums)` | 把序列拆成多个位置参数 |
| 函数定义 | `def f(*args)` | 把多余的位置参数收集成元组 |
| 列表 / 元组字面量 | `[*a, *b]` | 合并多个可迭代对象 |
| 字典 | `{**d1, **d2}`、`f(**d)` | 拆成键值对 |

常见例子：

```python
nums = [[1, 2, 3], [4, 5, 6]]

zip(*nums)              # 等价于 zip([1, 2, 3], [4, 5, 6])
                        # 产出 (1, 4) (2, 5) (3, 6)
list(zip(*nums))        # [(1, 4), (2, 5), (3, 6)]

[*[1, 2], *[3, 4]]      # [1, 2, 3, 4]
max(*[[3, 1, 2]])       # 等价于 max([3, 1, 2])，结果 3
```

`zip(*matrix)` 是矩阵转置的核心：`*` 把「行的列表」拆成「一行一个参数」，`zip` 再按位置把各行的同列元素咬合起来。行数不限，`zip(*[])` 返回空。

### 3.4 模块名与文件命名

`import` 语句接受的模块名必须是**合法标识符**。标识符规则：以字母或下划线开头，后续字符只能是字母、数字、下划线。

因此下列文件名无法被 import：

| 文件名 | 问题 | 实际报错 |
|---|---|---|
| `07-fibonacci.py` | 含连字符 | `SyntaxError`（被解析为 `07 - fibonacci`） |
| `07_fibonacci.py` | 数字开头 | `SyntaxError: invalid decimal literal` |
| `my file.py` | 含空格 | `SyntaxError` |

合法写法：`fibonacci.py`、`ex07_fibonacci.py`、`word_count.py`。

要点：

- 用 `python 文件名.py` 直接执行的脚本不受限制，但一旦需要被 import（被测试、被其他模块引用）就必须合法
- `importlib.import_module("07-fibonacci")` 以字符串传参可绕过语法检查，但不符合惯例，pytest 不会这样做
- 结论：文件名以字母或下划线开头，单词间用下划线，不用连字符、空格、数字开头

### 3.5 卫语句（guard clause）

在函数开头先拦掉边界与异常输入，用 `return` 直接结束，后面的主逻辑就不必再考虑这些情况：

```python
def fibonacci_list(n):
    if n <= 0:
        return []
    if n == 1:
        return [1]

    fib = [1, 1]
    for _ in range(2, n):
        fib.append(fib[-1] + fib[-2])
    return fib
```

不使用卫语句时，主逻辑必须嵌在 `if` 里，缩进逐层加深，且要额外写 `else`。卫语句把「特殊情况」全部集中在函数顶部，主逻辑从第一行起就是正常路径，可读性更好。

- 常见用途：参数校验、空值 / 空列表 / 负数处理
- 判断「非正数」应写 `n <= 0`：只写 `n == 0` 会漏掉负数，负数将走进主逻辑

## 4. 文件与路径

### 4.1 工作目录与相对路径

- **工作目录**（current working directory）：执行命令时所在的目录
- `pwd` 打印当前工作目录，`cd 路径` 切换
- **相对路径**不以 `/` 或盘符开头，从工作目录开始解析
- **绝对路径**完整指定，从盘符或 `/` 开始

同一行代码在不同工作目录下执行，解析结果不同：

```python
open("practice/data/sample-text.txt")
```

| 工作目录 | 实际查找的位置 |
|---|---|
| 仓库根目录 | `<根>/practice/data/sample-text.txt` ✓ |
| `practice/` | `<根>/practice/practice/data/sample-text.txt` ✗ |

第二种情况抛 `FileNotFoundError: [Errno 2] No such file or directory`。

关键结论：**相对路径相对的是工作目录，不是脚本文件所在的目录**。同一文件用终端 `uv run` 运行和用 VS Code 运行按钮运行，工作目录可能不同（后者以文件所在目录为工作目录），于是出现「刚才还能跑，现在报错」。

排查顺序：`pwd` 确认位置 → 核对路径拼写 → 检查是否多了一层同名目录。

让路径不依赖工作目录的写法：

```python
from pathlib import Path

BASE = Path(__file__).parent        # 本文件所在目录的绝对路径
path = BASE / "data" / "sample-text.txt"
```

- `__file__` 是当前脚本的路径，`Path(__file__).parent` 取所在目录
- Python 中获取工作目录：`Path.cwd()` 或 `os.getcwd()`

### 4.2 读文件

```python
with open(path, encoding="utf-8") as f:
    text = f.read()
```

- `open()` 返回文件对象，`read()` 把全部内容读成一个字符串
- `with` 保证退出代码块时自动关闭文件，即使中途抛异常
- `encoding` 显式指定编码。不指定时使用平台默认编码（Windows 传统上为 GBK/cp936，若启用了 UTF-8 模式则为 utf-8），因此读取含中文的文件时应始终写 `encoding="utf-8"`，避免换机器后报 `UnicodeDecodeError`
- 其他读法：`f.readlines()` 返回行列表；`for line in f:` 逐行迭代，处理大文件时更省内存

### 4.3 切分与计数

`str.split()` 的两种形式行为不同：

```python
"a  b\tc\n".split()      # ['a', 'b', 'c']     按任意空白切分，丢弃空串
"a  b\tc\n".split(" ")   # ['a', '', 'b\tc\n'] 只按单个空格切分，保留空串
```

统计词频的通用模式：

```python
counts = {}
for w in words:
    counts[w] = counts.get(w, 0) + 1
```

- `dict.get(key, default)`：键存在返回对应值，不存在返回 `default`，不会抛 `KeyError`
- 写成 `counts[w] += 1` 时，键不存在会抛 `KeyError`

取「值最大的键」：

```python
max(counts, key=counts.get)
```

- 不带 `key` 时比较的是键本身（按字母序），返回字母序最大的键
- `key=counts.get` 把比较依据换成对应的值，返回出现次数最多的键
- 出现并列时返回最先遇到的那个（字典保持插入顺序）

两者结果可能不同，注意区分：

```python
c = {"zebra": 1, "ant": 5}
max(c)                  # 'zebra'  字母序最大
max(c, key=c.get)       # 'ant'    次数最多
```

## 5. 测试

### 5.1 安装与配置

```bash
uv add --dev pytest
```

`--dev` 把 pytest 记入 `pyproject.toml` 的 `[dependency-groups]` 下 `dev` 组，与主依赖分开：主依赖是运行代码必需的，dev 组只在开发和测试时需要。部署时可用 `uv sync --no-dev` 跳过。

```toml
[tool.pytest.ini_options]
pythonpath = ["practice"]
testpaths = ["tests"]
```

- `pythonpath`：把目录加入 import 搜索路径，测试文件可以直接 `import 模块名`
- `testpaths`：限定搜索测试的目录，减少无关扫描

验证：`uv run pytest --version`

### 5.2 三个核心概念

**一、测试函数**

名字以 `test_` 开头，函数体用 `assert` 声明预期：

```python
def test_first_five():
    assert fibonacci_list(5) == [1, 1, 2, 3, 5]
```

**二、断言**

`assert 条件`：条件为真则静默通过；为假则抛 `AssertionError`，并打印两侧的实际值。

```python
assert fibonacci_list(1) == [1]
# AssertionError: assert [1, 1] == [1]
```

一个测试函数只放一个断言——失败时只报第一个，多个断言会互相掩盖。

**三、发现规则**

pytest 按命名查找，不符合规则的不会被收集执行：

| 对象 | 规则 |
|---|---|
| 文件 | `test_*.py` 或 `*_test.py` |
| 函数 | `test_*` |
| 类 | `Test*`（且不含 `__init__`） |

写完没跑起来，先检查命名。

### 5.3 常用命令

| 命令 | 作用 |
|---|---|
| `uv run pytest` | 运行全部测试 |
| `uv run pytest -v` | 逐条列出每个测试及结果 |
| `uv run pytest -q` | 精简输出 |
| `uv run pytest -x` | 遇到第一个失败即停止 |
| `uv run pytest -k 关键字` | 只运行名字含关键字的测试 |
| `uv run pytest --lf` | 只重跑上次失败的测试 |
| `uv run pytest -s` | 不捕获输出，显示测试中的 print |
| `uv run pytest tests/test_x.py` | 只跑指定文件 |
| `uv run pytest tests/test_x.py::test_y` | 只跑指定函数 |

### 5.4 失败时先判断改哪边

测试失败只说明「测试与代码不一致」，不等于代码有错。

| 现象 | 判据 | 改哪边 |
|---|---|---|
| 函数返回值与需求不符 | 需求 / 数学定义 | 改代码 |
| 测试的期望值或判断写错 | 需求 / 数学定义 | 改测试 |

做法：先独立确定「正确答案是什么」，再看代码与测试各自偏离在哪。若一个断言里同时错了多处，先修一处、跑一次，否则两个错误会互相掩盖，报错信息看不出问题。

### 5.5 三个高频坑

**一、改完没保存。** pytest 读磁盘文件，编辑器里的是内存副本，`Ctrl+S` 才落盘。症状是「明明改了，报错一模一样」。标签页上的小圆点表示未保存。

**二、用 `python test_x.py` 运行测试。** 测试文件里只有 `def`，没有执行语句，用 python 跑不会有任何结果。测试必须由 pytest 收集并执行。

**三、模块级代码在 import 时执行。** 测试文件 `import 模块` 时，模块顶层的 `print(...)` 和函数调用都会真的运行。脚本自身的测试代码应放在：

```python
if __name__ == "__main__":
    print(fibonacci_list(20))
```

`__name__` 在直接运行该文件时为 `"__main__"`，被 import 时为模块名，因此这段代码只在直接执行时生效。

## 6. Linux 常用命令

### 6.1 命令的通用结构

```
工具   [选项]    [参数...]
grep   -rn       "print"   src/
```

- **选项**（option/flag）以 `-` 或 `--` 开头，控制行为。短选项可合并，`ls -la` 等价于 `ls -l -a`；长选项 `--include="*.py"` 更易读
- **参数**是命令作用的对象，通常是路径或字符串
- 顺序：选项一般可任意排列，但**参数有位置要求**——`grep 模式 文件` 中模式必须在文件之前
- 查帮助用 `命令 --help`。Git Bash 下 `man` 通常不可用，以 `--help` 为主

### 6.2 ls：列出目录内容

| 选项 | 作用 |
|---|---|
| `-l` | 长格式，每行一个条目，含权限、大小、修改时间 |
| `-a` | 显示以 `.` 开头的隐藏文件（`.venv`、`.gitignore`、`.git`） |
| `-h` | 大小带单位，需与 `-l` 连用（`ls -lh`） |
| `-t` | 按修改时间排序，最新在前 |
| `-r` | 反向排序，常与 `-t` 连用（`ls -ltr` 最旧在前） |
| `-R` | 递归列出子目录 |

`ls -l` 一行有 7 个字段：

```
-rw-r--r--  1  user  group   502  Nov  8 11:44  01-sum.py
└────┬───┘  │   │      │      │       │           │
  权限位     │   │      │      │       │           └ 文件名
   10 字符   │   │      │      │       └ 最后修改时间
            │   │      │      └ 字节数
            │   │      └ 所属组
            │   └ 所有者
            └ 硬链接数（目录则为子目录数）
```

权限位 10 个字符的读法：

```
-  rw-  r--  r--
│   │    │    └ 其他人权限
│   │    └ 同组用户权限
│   └ 所有者权限
└ 文件类型：- 普通文件，d 目录，l 符号链接
```

每组三字符固定顺序为 `rwx`：读、写、执行，不具备该权限则显示 `-`。

### 6.3 cd：切换目录

| 写法 | 去向 |
|---|---|
| `cd 路径` | 指定目录 |
| `cd` 或 `cd ~` | 家目录 |
| `cd ..` | 上一级 |
| `cd ../..` | 上两级 |
| `cd -` | 上一次所在的目录，用于来回切换 |
| `cd /` | 根目录 |

**`cd` 不带参数是回家目录，不是回项目根目录。** 这是路径找错时最高频的误判，先 `pwd` 确认位置再操作。

### 6.4 grep：在文件内容中搜索字符串

```
grep [选项] 模式 路径...
```

| 选项 | 作用 |
|---|---|
| `-r` | 递归搜索子目录，搜索目录时必须加 |
| `-n` | 输出行号 |
| `-i` | 忽略大小写 |
| `-v` | 反向，输出不含该模式的行 |
| `-c` | 只输出匹配的行数 |
| `-l` | 只输出含匹配内容的文件名 |
| `-o` | 只输出匹配到的片段，配合 `wc -l` 统计出现次数 |
| `--include="*.py"` | 只搜索指定类型的文件 |
| `--exclude-dir=".venv"` | 跳过指定目录 |

```bash
grep -rn "print" src/                          # 最常用形式
grep -rn "def " src/ --include="*.py" | wc -l  # 统计函数个数
```

三个容易错的点：

- **匹配对象是整行文本，不是某个字段。** `grep -i python` 会捞到路径里含 `python` 的无关进程（例如 VS Code 扩展的 `pet.exe`），过滤进程名应写 `grep -i "python\.exe"`
- 模式中的 `.` `*` `[` 等是正则元字符，要匹配字符本身需转义
- **`wc -l` 数的是行数，不是出现次数。** 一行里有三个 `print` 只算 1 行

退出码：`0` 找到，`1` 没找到，`2` 出错。脚本中用 `if grep -q 模式 文件; then` 做条件判断。

### 6.5 find：按条件查找文件

```
find 起始目录 [条件] [动作]
```

| 条件 | 作用 |
|---|---|
| `-name "*.py"` | 按文件名匹配，必须加引号 |
| `-type f` / `-type d` | 只要普通文件 / 只要目录 |
| `-not -path "./.venv/*"` | 排除指定路径 |
| `-mtime -7` | 7 天内修改过（`+7` 表示 7 天前） |
| `-size +1M` | 大于 1 MB |
| `-maxdepth 2` | 只搜两层以内，应放在其他条件之前 |

```bash
find . -name "*.py" -not -path "./.venv/*" | wc -l
find . -name "*.pyc" -delete            # 默认动作是打印，加动作可执行命令
```

**`grep` 与 `find` 的分工**：`grep` 搜文件**内容**，`find` 找文件**本身**。混淆这两个是新手典型症状。

### 6.6 ps：查看进程

| 命令 | 说明 |
|---|---|
| `ps aux` | BSD 风格，列出所有进程及 CPU/内存占用（Linux/macOS） |
| `ps -ef` | System V 风格，字段不同（Linux） |
| `ps -W` | Git Bash（MSYS2）下查看 Windows 进程 |

Git Bash 自带的是 MSYS2 精简版 `ps`，不支持 `aux` 这类完整参数，查看 Windows 进程必须用 `-W`。

```bash
ps aux | grep "[p]ython"     # 排除 grep 自身那一行
```

`[p]ython` 是正则写法：能匹配 `python`，但那一行文本里显示的是 `[p]ython`，所以不会匹配到自己。

结束进程：`kill PID`（发送 TERM 信号，让程序自行退出）；`kill -9 PID` 强制终止，仅在普通 `kill` 无效时使用。

### 6.7 chmod：修改权限

```bash
chmod 755 script.sh     # 数字式
chmod u+x script.sh     # 符号式
```

数字式由三位八进制数组成，`r=4`、`w=2`、`x=1`，按需相加：

| 数字 | 权限 | 含义 |
|---|---|---|
| `7` | `rwx` | 读 + 写 + 执行 |
| `6` | `rw-` | 读 + 写 |
| `5` | `r-x` | 读 + 执行 |
| `4` | `r--` | 只读 |

`755` = `rwxr-xr-x`：所有者全权，同组与其他用户可读可执行。

符号式的对象字母：`u` 所有者、`g` 同组、`o` 其他人、`a` 全部；操作符 `+` 添加、`-` 移除、`=` 直接设定。

- `.py` 文件**不需要** `+x`：它由 `python 文件.py` 调用，不是自身执行
- 需要 `+x` 的是带 shebang（`#!/bin/bash`）的脚本，通过 `./脚本.sh` 直接运行
- Windows 文件系统不存储 Unix 权限位，Git Bash 下 `chmod` 主要影响 Git 记录的 executable 位

### 6.8 ssh：远程登录

```bash
ssh 用户名@主机           # 默认 22 端口
ssh -p 2222 用户名@主机   # 指定端口
ssh -V                   # 查看客户端版本
```

- 首次连接会提示确认主机指纹，输入 `yes` 后写入 `~/.ssh/known_hosts`
- **免密登录**：本地执行 `ssh-keygen -t ed25519` 生成密钥对，把公钥 `~/.ssh/id_ed25519.pub` 追加到服务器的 `~/.ssh/authorized_keys`
- 同一套密钥可用于 GitHub：公钥登记到 GitHub 的 SSH Keys 后，可用 `git clone git@github.com:用户/仓库.git`
- 传输文件：`scp 本地文件 用户名@主机:远程路径`
- 退出会话：`exit` 或 `Ctrl+D`

### 6.9 管道与重定向

| 符号 | 作用 | 例子 |
|---|---|---|
| `\|` | 把左边命令的 stdout 作为右边命令的 stdin | `ls -l \| grep ".py"` |
| `>` | 覆盖写入文件 | `echo "内容" > file.txt` |
| `>>` | 追加写入文件 | `echo "内容" >> file.txt` |
| `2>` | 重定向 stderr | `python x.py 2> err.log` |
| `&>` | 同时重定向 stdout 和 stderr | `python x.py &> all.log` |

- 三个标准流的编号：stdin 为 0，stdout 为 1，stderr 为 2
- `>` 是覆盖，`>>` 是追加。连续用 `>` 写入多行，文件里只剩最后一行
- 管道让简单命令可以组合：`grep -rn "def " src/ | wc -l` 即「找出所有函数定义，再数行数」

### 6.10 通配符

| 写法 | 匹配 |
|---|---|
| `*` | 任意多个字符（不跨 `/`） |
| `?` | 任意单个字符 |
| `[abc]` | 方括号内任一字符 |
| `{a,b}` | 花括号展开，生成多个独立参数（不是通配符） |

**通配符由 shell 展开，不是命令自己处理。** 因此 `find -name "*.py"` 必须加引号：不加引号时 shell 会先把 `*.py` 展开成当前目录的文件列表，`find` 收到的就成了一串具体文件名。

### 6.11 路径写法速记

| 写法 | 含义 |
|---|---|
| `/` | 根目录 |
| `~` | 家目录 |
| `.` | 当前目录 |
| `..` | 上一级目录 |
| `/c/Users/名字` | Git Bash 中 C 盘路径的写法 |

Git Bash 使用 POSIX 风格路径（`/c/...`），Windows 原生程序使用 `C:\...`。多数命令两者都能识别，写脚本时统一用 `/c/...` 更稳。

## 7. 格式化与静态检查（ruff）

### 7.1 两个功能的分工

| 命令 | 作用 | 是否修改文件 |
|---|---|---|
| `ruff format` | 改格式：空格、缩进、引号、行宽、末尾换行 | 是（加 `--diff` 则只预览） |
| `ruff check` | 查问题：语法错误、未使用变量、导入顺序 | 否（加 `--fix` 才改） |

一句话：`format` 管「好不好看」，`check` 管「有没有毛病」。两者互补，不重叠。

### 7.2 安装

```bash
uv add --dev ruff      # 装进开发依赖组
uv run ruff --version
```

编辑器中调用还需安装 VS Code 扩展 `charliermarsh.ruff`，仅装 Python 包不够。

### 7.3 三个常用命令

```bash
uv run ruff format .        # 格式化当前目录下全部 Python 文件
uv run ruff check .         # 检查问题，只报告不修改
uv run ruff check --fix .   # 检查并自动修复可修复的问题
```

- 统一用 `uv run` 开头，确保调用的是项目虚拟环境里的版本
- `.` 可替换为具体文件或目录，只处理该范围
- `ruff format --diff .` 只输出将要做的修改，不写入文件，适合提交前预览
- `ruff format --check .` 不写入任何文件，只判断「是否都已格式化」，未格式化时退出码非 0
- `ruff check` 发现问题时退出码非 0，可用于 CI 判断是否放行

### 7.4 配置

写在 `pyproject.toml`，随仓库一起提交：

```toml
[tool.ruff]
line-length = 88
target-version = "py313"
# 文档里的代码块为对齐和对照保留人工排版，不参与自动格式化
extend-exclude = ["*.md", "**/*.md"]

[tool.ruff.lint]
select = ["E4", "E7", "E9", "F", "I"]

[tool.ruff.format]
quote-style = "double"
```

| 规则码 | 检查内容 |
|---|---|
| `E4` | 导入语句位置问题（导入不在文件顶部、一行导入多个模块、通配符导入） |
| `E7` | 语句级问题（一行多条语句、与 `None`/`True` 比较用 `==`、裸 `except`、lambda 赋值） |
| `E9` | 运行时错误（语法错误、文件读写错误） |
| `F` | Pyflakes：未使用的变量与导入、重复定义、未定义名字 |
| `I` | isort：导入顺序与分组 |

需要更严格时可追加 `E`（全部 pycodestyle 风格规则）、`W`（警告）、`B`（bugbear，常见逻辑陷阱）、`UP`（升级到现代语法）。

### 7.5 编辑器集成

`.vscode/settings.json`：

```json
"[python]": {
  "editor.defaultFormatter": "charliermarsh.ruff",
  "editor.formatOnSave": true,
  "editor.codeActionsOnSave": {
    "source.organizeImports": "explicit"
  }
}
```

- `formatOnSave` 为 `true` 时，保存文件自动格式化
- 手动格式化快捷键 `Shift+Alt+F`
- 扩展安装后需重载窗口才生效：`Ctrl+Shift+P` → `Reload Window`

### 7.6 `ruff format` 具体会改什么

- 运算符两侧、逗号与冒号后的空格
- 缩进统一为 4 个空格
- 字符串引号统一（`quote-style` 默认双引号）
- 超过 `line-length` 的行自动折行
- 顶层定义之间补两个空行，类内方法之间补一个
- 文件末尾补换行
- 较新版本还会格式化 Markdown 文件中的 Python 代码块

只调整空白与标点，不改变量名、不改变逻辑。

**注意**：Markdown 中的代码块若为了对照阅读而做了人工对齐（注释列对齐、并列展示多种写法），自动格式化会把这些空格压掉，反而降低可读性。文档目录应通过 `extend-exclude` 排除：

```toml
[tool.ruff]
extend-exclude = ["*.md", "**/*.md"]
```

## 8. SQL 与 MySQL

### 8.1 基本概念

- **数据库**不是文件，而是一个持续运行的服务进程，按「表」组织数据，支持并发读写和索引加速
- **表**由行（记录）和列（字段）构成，每列有固定的数据类型
- **主键**（PRIMARY KEY）唯一标识一行，不可重复、不可为 NULL
- **外键**（FOREIGN KEY）指向另一张表的主键，用于表达表间关系

SQL 语句分类：

| 类别 | 关键字 | 用途 |
|---|---|---|
| DDL | `CREATE` `ALTER` `DROP` | 定义库、表结构 |
| DML | `INSERT` `UPDATE` `DELETE` | 增删改数据 |
| DQL | `SELECT` | 查询数据 |
| DCL | `GRANT` `REVOKE` | 权限管理（应用开发中少用） |

### 8.2 建库与建表

```sql
CREATE DATABASE IF NOT EXISTS 库名 CHARACTER SET utf8mb4;
USE 库名;

CREATE TABLE 表名 (
    id    INT PRIMARY KEY AUTO_INCREMENT,
    name  VARCHAR(20) NOT NULL,
    price DECIMAL(10, 2),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

**字符集必须用 `utf8mb4`。** MySQL 中的 `utf8` 是残缺实现，最多 3 字节，存不了 emoji 和部分生僻汉字；`utf8mb4` 是完整的 4 字节 UTF-8。MySQL 8.0 起默认已是 `utf8mb4`，但显式写出更安全。

常用数据类型：

| 类型 | 用途 |
|---|---|
| `INT` / `BIGINT` | 整数 |
| `DECIMAL(m, n)` | 精确小数，**金额必须用它**，`FLOAT`/`DOUBLE` 有精度误差 |
| `VARCHAR(n)` | 变长字符串，n 为最大字符数 |
| `TEXT` | 长文本 |
| `DATE` / `DATETIME` | 日期 / 日期时间 |

常用约束：`PRIMARY KEY`（主键）、`NOT NULL`（非空）、`UNIQUE`（唯一）、`DEFAULT`（默认值）、`AUTO_INCREMENT`（自增）。

### 8.3 插入数据

```sql
INSERT INTO 表名 (列1, 列2, 列3) VALUES
    (值1, 值2, 值3),
    (值4, 值5, 值6);
```

- 列名列表可省略，此时必须按建表顺序给出全部列的值
- 字符串和日期用单引号，数字不加引号，`NULL` 直接写 `NULL`
- 一条 `INSERT` 插入多行比多条单行 `INSERT` 快得多

### 8.4 单表查询

```sql
SELECT   要输出的列
FROM     表名
WHERE    筛选行的条件
ORDER BY 排序列 [ASC|DESC]
LIMIT    行数 [OFFSET 跳过的行数];
```

书写顺序固定为 `SELECT → FROM → WHERE → ORDER BY → LIMIT`，**执行顺序则是 `FROM → WHERE → SELECT → ORDER BY → LIMIT`**。这与「别名为什么能在 ORDER BY 用、不能在 WHERE 用」直接相关：`WHERE` 执行时 `SELECT` 里的别名还不存在。

**SELECT 子句**

```sql
SELECT * FROM 表;                        -- 所有列
SELECT 列1, 列2 FROM 表;                  -- 指定列
SELECT 列 AS 别名 FROM 表;                -- 起别名
SELECT 价格 * 数量 AS 金额 FROM 表;        -- 算式
SELECT DISTINCT 列 FROM 表;               -- 去重
```

正式代码中不用 `SELECT *`：表结构变化会改变输出列数，且无法只读需要的字段。

**WHERE 常用条件**

| 写法 | 含义 |
|---|---|
| `= \> \< \>= \<=` | 比较运算 |
| `!=` 或 `<>` | 不等于 |
| `AND` `OR` `NOT` | 逻辑组合，**`AND` 优先级高于 `OR`** |
| `BETWEEN a AND b` | 闭区间，两端都包含 |
| `IN (a, b, c)` | 等于列表中任意一个 |
| `LIKE '模式'` | 模糊匹配，`%` 任意多个字符，`_` 单个字符 |
| `IS NULL` / `IS NOT NULL` | 判断空值 |

**ORDER BY**

```sql
ORDER BY 列1              -- 升序，ASC 可省略
ORDER BY 列1 DESC         -- 降序
ORDER BY 列1, 列2 DESC    -- 多列，前者优先，相同才看后者
```

- 不写 `ORDER BY` 时，返回顺序由存储引擎决定，**不是插入顺序**，不能依赖
- 因此 `LIMIT` 必须与 `ORDER BY` 配合，否则「前 N 名」每次结果可能不同
- 可按列序号排序（`ORDER BY 2`），但列顺序一改就错，不建议

**LIMIT**

```sql
LIMIT 3               -- 前 3 行
LIMIT 3 OFFSET 3      -- 跳过 3 行后取 3 行，OFFSET 从 0 计数
```

### 8.5 多表连接 JOIN

数据拆成多张表存放，避免重复存储与更新不一致：用户信息存一次，订单里只记 `user_id`。查询时再拼回来。**用编号建立关系，而非复制内容，这就是「关系型」的含义。**

```sql
SELECT 列
FROM 表A 别名a
JOIN 表B 别名b ON a.关联列 = b.关联列;
```

给表起别名有两个作用：少打字；两表有同名列时必须用它限定，否则报 `Column 'x' in field list is ambiguous`。

| 类型 | 保留哪些行 | 写法 |
|---|---|---|
| 内连接 | 两表**都匹配上**的行 | `JOIN` 或 `INNER JOIN` |
| 左连接 | **左表全部**，右表匹配不上填 NULL | `LEFT JOIN` |
| 右连接 | 右表全部 | `RIGHT JOIN` |
| 全连接 | 两表全部 | MySQL **不支持** `FULL OUTER JOIN` |

`RIGHT JOIN` 实务中很少用——把两表位置对调写成 `LEFT JOIN` 即可。

**三个关键结论：**

**一、`INNER JOIN` 会丢弃关联列为 NULL 的行。** 因为 `NULL = 1` 的结果是 `NULL` 而非 TRUE，配对失败。需要保留这些行时用 `LEFT JOIN`。

**二、一对多关系会让结果行数增加。** 一个用户有 5 个订单，关联后该用户出现 5 次。行数变化是判断连接是否写错的第一个信号。

**三、`ON` 是连接条件，`WHERE` 是连接完成之后的过滤。**

```sql
-- 错误：想保留左表全部，但 WHERE 把补出来的 NULL 行滤掉了
SELECT u.name, o.amount
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
WHERE o.amount > 100;          -- 退化为 INNER JOIN

-- 正确：条件写进 ON
SELECT u.name, o.amount
FROM users u
LEFT JOIN orders o
       ON u.id = o.user_id
      AND o.amount > 100;
```

**`ON` 与 `WHERE` 的差异只在 LEFT/RIGHT JOIN 时显现**；`INNER JOIN` 下两者结果相同，因为不会产生补出来的 NULL 行。

**漏写 `ON` 会产生笛卡尔积**：两表所有行两两组合，结果行数 = 左表行数 × 右表行数（5 行 × 10 行 = 50 行），且不报错。看到 JOIN 后行数异常膨胀，先检查连接条件是否写漏。

### 8.6 分组聚合 GROUP BY

单表查询是「一行进、一行出」，`GROUP BY` 是「多行进、一组一行出」：按某列的值归类，每组算一个汇总值。

```sql
SELECT dept_id, COUNT(*) FROM employees GROUP BY dept_id;
```

| 聚合函数 | 作用 | 注意事项 |
|---|---|---|
| `COUNT(*)` | 结果集行数 | 含 NULL 行 |
| `COUNT(列)` | 该列非空值个数 | 忽略 NULL |
| `SUM(列)` | 求和 | 忽略 NULL |
| `AVG(列)` | 平均 | **分母是非空个数**，不是总行数 |
| `MAX(列)` / `MIN(列)` | 最大 / 最小 | 忽略 NULL |

**数值处理**：`ROUND(值, 小数位数)` 四舍五入，如 `ROUND(AVG(salary), 1)` 保留一位小数。`AVG` 默认返回 4 位小数。

**多列分组**：`GROUP BY 列1, 列2` 按两列的组合分组。列的先后顺序不改变结果，只影响阅读。

**`SELECT` 中只能出现分组列或聚合函数。** 写其他列会报 `ERROR 1055`，因为一组内该列有多个值，数据库无法决定显示哪一个。MySQL 8 默认开启 `ONLY_FULL_GROUP_BY` 强制执行此规则。

例外：**分组列是主键时，可以选择该表其他列**。主键唯一确定一行，其他列的值随之确定（函数依赖）。`GROUP BY 用户表.id` 时可以 `SELECT 用户表.name`，换成非主键列则报错。

**`WHERE` 与 `HAVING`**

| | 作用对象 | 执行时机 | 能否用聚合函数 |
|---|---|---|---|
| `WHERE` | 行 | 分组**前** | 不能 |
| `HAVING` | 组 | 分组**后** | 能 |

```sql
SELECT dept_id, AVG(salary) AS 平均工资
FROM employees
WHERE salary > 10000         -- 先筛掉不满足条件的行
GROUP BY dept_id
HAVING AVG(salary) > 18000;  -- 再筛掉平均工资不达标的组
```

**筛「行」用 `WHERE`，筛「组」用 `HAVING`。**

加入分组后的完整执行顺序：

```
FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT
```

`WHERE` 位于 `GROUP BY` 之前，那一刻尚未分组，因此 `WHERE` 中不能使用聚合函数。这也解释了别名为何能在 `ORDER BY` 使用而不能在 `WHERE` 使用：`WHERE` 执行时 `SELECT` 里的别名还不存在。

**`GROUP BY` 把 `NULL` 当作一个普通值单独成组**，不会丢弃这些行。这与 `= NULL` 恒为假的行为不同，容易在核对总数时出错。

**报表中最常见的组合与陷阱**

```sql
-- 每个部门的名称和人数，无人部门显示 0
SELECT d.dept_name, COUNT(e.emp_id)
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id;
```

必须写 `COUNT(e.emp_id)` 而不能写 `COUNT(*)`：`LEFT JOIN` 会给无人的部门补一行，`COUNT(*)` 把这一行也计入，结果是 1 而不是 0。**判断「右表有没有数据」时，`COUNT` 的必须是右表的列。**

### 8.7 NULL 的特殊行为

`NULL` 表示「未知」，不是 0、不是空字符串。任何与它比较或运算的结果都是 `NULL`。实测结果：

| 表达式 | 结果 | 说明 |
|---|---|---|
| `NULL = NULL` | `NULL` | 不是 TRUE |
| `NULL != NULL` | `NULL` | 同样不是 TRUE |
| `IS NULL` | TRUE | 判断空值只能用它 |
| `1 + NULL` | `NULL` | 算术运算传染 |
| `NULL AND 1` | `NULL` | 三值逻辑 |
| `NULL OR 1` | TRUE | 只要有一个 TRUE 就为 TRUE |

由此产生的三个后果：

**一、`WHERE 列 = NULL` 永远返回空结果，且不报错。** 必须写 `IS NULL`。这是 SQL 中最隐蔽的错误类型——没有异常、没有提示，只是少了几行数据。

**二、排序时 `NULL` 被视为最小值。** 升序排在**最前**，降序排在**最后**。这与「空值应该垫底」的直觉相反。

**三、聚合函数忽略 `NULL`。**

| 写法 | 含义 |
|---|---|
| `COUNT(*)` | 统计所有行，包含 NULL |
| `COUNT(列)` | 统计该列的**非空**值个数 |
| `COUNT(DISTINCT 列)` | 统计非空的不同值个数 |

所以 `COUNT(*)` 和 `COUNT(某个可空列)` 结果可能不同，不能混用。

**实践要点**：做排名、取 TOP N、算平均值之前，先确认目标列是否存在 `NULL`。需要排除时加 `WHERE 列 IS NOT NULL`。

### 8.8 执行 SQL 的方式

**连接参数**

```bash
mysql -u 用户名 -h 主机地址 -P 端口 -p
```

| 参数 | 含义 |
|---|---|
| `-u` | 用户名 |
| `-h 127.0.0.1` | 通过 TCP 连接本机，不写时尝试本机 socket，Windows 下常失败 |
| `-P` | 端口，默认 3306 |
| `-p` | 提示输入密码；无密码则不写 |
| `--default-character-set=utf8mb4` | 传输编码，不指定时按系统默认（可能为 GBK），中文会乱码 |
| `-D 库名` | 指定默认数据库 |

**三种执行方式**

```bash
# 1. 单条语句后退出
mysql -u root -h 127.0.0.1 -D 库名 -e "SELECT * FROM 表;"

# 2. 执行整个文件（推荐）
mysql -u root -h 127.0.0.1 < 脚本.sql

# 3. 进入交互式命令行，逐条输入
mysql -u root -h 127.0.0.1 -D 库名
```

文件方式执行时，脚本开头应写 `USE 库名;`，使脚本自包含，无需额外指定 `-D`。

**Windows 终端中文乱码**：先执行 `chcp.com 65001` 把控制台代码页切到 UTF-8。该命令只对当前窗口生效。

### 8.9 命令与文件内容的边界

| 位置 | 应写什么 |
|---|---|
| 终端 | 命令，如 `mysql ... -e "SQL"`、`cd`、`git add` |
| `.sql` 文件 | 只有 SQL 语句，以 `SELECT` / `CREATE` / `INSERT` / `--` 开头 |

把整条 `mysql -u root ... -e "..."` 命令写进 `.sql` 文件，MySQL 会把它当 SQL 解析并报：

```
ERROR 1064 (42000): You have an error in your SQL syntax ... near 'mysql -u root ...'
```

`-e "..."` 外层那对引号属于 shell 的参数分组语法，文件里没有 shell 参与，不需要保留。

判断方法：**文件内容应当能被某个程序直接读懂**。把文件内容粘回终端能执行，说明那是命令，放错了地方。

### 8.10 书写惯例

- 关键字大写（`SELECT` `FROM` `WHERE`），表名列名小写，便于区分
- 每条语句以分号结尾
- 单行注释 `-- `（`--` 后必须有空格），多行注释 `/* ... */`
- 长语句按子句换行，每个子句单独一行，缩进对齐

**表名大小写**：Windows 上 MySQL 默认表名不区分大小写，`Employees` 与 `employees` 视为同一张表；**Linux 上严格区分**，生产环境多为 Linux。统一写小写，避免换环境后报 `Table doesn't exist`。

**分号不能省**：缺少分号时，客户端会把下一条语句接到当前语句后面，报语法错误。偶尔因为中间隔着注释行而侥幸执行成功（注释行会触发发送），这种“能跑”不可依赖。

**改完 SQL 必须重跑验证**：删掉一个 `WHERE`、改错一个 `>=`，语句照样执行、不报任何错，只是结果行数变了。**SQL 的错误大多不是报错，而是数字不对。** 修改后至少核对结果行数与几个关键值是否仍符合预期。

## 9. 窗口函数与子查询

### 9.1 窗口函数解决什么问题

`GROUP BY` 的代价是**丢失明细**：能算出「每组最大值是多少」，算不出「取得最大值的是谁」，因为分组后姓名那一列已不存在。

窗口函数在**保留全部行的同时**，为每行附加它所属分组的统计值：

```
name   salary   部门总薪
孙八   30000    70000
李四   22000    70000
张三   18000    70000
```

行数不变，每行多出一列。`PARTITION BY` 与 `GROUP BY` 同样是划分子集，区别只在**它不合并行**。

### 9.2 语法与三类函数

```sql
函数() OVER (
    PARTITION BY 分区列    -- 窗口范围，相当于不合并行的 GROUP BY
    ORDER BY 排序列        -- 窗口内顺序，可选
)
```

| 类别 | 函数 | 用途 |
|---|---|---|
| 排名 | `ROW_NUMBER()` `RANK()` `DENSE_RANK()` | 组内编号 |
| 聚合 | `SUM` `AVG` `COUNT` `MAX` `MIN` | 组内汇总或累计 |
| 偏移 | `LAG(列)` `LEAD(列)` | 取上一行 / 下一行的值，用于环比 |

### 9.3 三种排名函数的差异

并列时的处理方式不同，用 `salary` 降序实测（李四与王二同为 22000）：

| name | salary | ROW_NUMBER | RANK | DENSE_RANK |
|---|---|---|---|---|
| 孙八 | 30000 | 1 | 1 | 1 |
| 李四 | 22000 | 2 | 2 | 2 |
| 王二 | 22000 | **3** | **2** | **2** |
| 张三 | 18000 | 4 | **4** | **3** |

- `ROW_NUMBER`：强行编号，并列也给不同号
- `RANK`：并列同名次，**下一个号跳过**（如体育比赛名次）
- `DENSE_RANK`：并列同名次，**下一个号不跳**，适合“第几档”这类语义

**选哪个取决于要「一个人」还是「一批人」**：取每组最高/最低的那一条，用 `ROW_NUMBER`；并列的都要，用 `RANK`。

### 9.4 聚合函数 + OVER：`ORDER BY` 改变含义

```sql
-- 不带 ORDER BY：整组汇总，组内每行显示同一个值
SUM(salary) OVER (PARTITION BY dept_id)

-- 带 ORDER BY：从窗口第一行累计到当前行
SUM(salary) OVER (PARTITION BY dept_id ORDER BY salary DESC)
```

### 9.5 `RANGE` 与 `ROWS`：排序键重复时的差异

`OVER (ORDER BY 列)` 的**默认窗口是 `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`**，注意是 `RANGE` 而非 `ROWS`。

| 模式 | 边界按什么划分 |
|---|---|
| `RANGE`（默认） | 按**值**。排序值相同的行处于同一位置，一并纳入窗口 |
| `ROWS` | 按**行**。严格逐行累加 |

按入职年份（有重复）实测：

| name | 入职年 | salary | RANGE 累计 | ROWS 累计 |
|---|---|---|---|---|
| 张三 | 2020 | 18000 | **107000** | **85000** |
| 王二 | 2020 | 22000 | **107000** | **107000** |

同为 2020 年的两人，`RANGE` 给出相同的累计值（互相被纳入），`ROWS` 给出不同的值。

**处理方式取决于需求**：

- 要「每人一个不同的累计值」→ 排序键必须唯一，加唯一列兜底：`ORDER BY hire_date, emp_id`
- 要「同一档次共享同一汇总值」→ 保留重复键，用默认的 `RANGE`

累计数字对不上时，先检查排序键是否存在重复值。

### 9.6 完整执行顺序与各子句的能力边界

```
FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT
```

| 子句 | 执行阶段 | 能用什么 | 不能用什么 |
|---|---|---|---|
| `WHERE` | 取行之后、分组之前 | 表中已有列 | 聚合函数、窗口函数、`SELECT` 别名 |
| `GROUP BY` | 分组 | 表中已有列 | 聚合函数、别名 |
| `HAVING` | 分组之后 | 聚合函数、分组列 | 窗口函数 |
| `SELECT` | 输出 | 全部 | — |
| `ORDER BY` | 排序 | 窗口函数、`SELECT` 别名 | — |

由此产生三条实际限制：

**一、`WHERE` 中不能用聚合函数**，因为那一刻尚未分组。

**二、`WHERE` 中不能用 `SELECT` 定义的别名**，因为别名在 `SELECT` 阶段才产生。`ORDER BY` 可以用别名，因为它位于 `SELECT` 之后。

**三、`WHERE` 中不能用窗口函数**，报错：

```
ERROR 3593 (HY000): You cannot use the window function 'rank' in this context.
```

窗口函数属于 `SELECT` 阶段的计算结果，`WHERE` 执行时它并不存在。要过滤窗口函数的结果，必须**先算再筛**，即外包一层子查询或 CTE。

### 9.7 子查询

一个 `SELECT` 的结果可以作为另一个 `SELECT` 的值、条件或数据源。用于表达「先算一步，再基于结果继续筛」的逻辑。

**用在 `FROM` 中（派生表）**：解决过滤窗口函数结果的问题。

```sql
SELECT t.name, t.dept_name, t.salary
FROM (
    SELECT e.name, d.dept_name, e.salary,
           ROW_NUMBER() OVER (PARTITION BY e.dept_id ORDER BY e.salary ASC) AS rk
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
) t                        -- 派生表必须起别名
WHERE t.rk = 1;
```

内层先算出「每行 + 编号」，外层再筛 `rk = 1`。对内层而言它是完整查询，对外层而言它就是一张临时表，因此别名不可省略。

**用在 `WHERE` 中（标量子查询 / `IN`）**：

```sql
-- 返回单个值，可用于比较运算
SELECT name, salary FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- 返回一列多行，用 IN
SELECT name FROM employees
WHERE dept_id IN (SELECT dept_id FROM departments WHERE city = '北京');
```

**`EXISTS` / `NOT EXISTS`**：只判断“有没有结果”，不关心内容，内部写 `SELECT 1` 即可。

```sql
SELECT dept_name FROM departments d
WHERE NOT EXISTS (SELECT 1 FROM employees e WHERE e.dept_id = d.dept_id);
```

同一需求也可用 `LEFT JOIN ... WHERE 右表主键 IS NULL` 实现。

### 9.8 CTE（`WITH`）

把子查询提到语句开头定义，之后可当表使用。

```sql
WITH ranked AS (
    SELECT e.name, d.dept_name, e.salary,
           ROW_NUMBER() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rk
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
)
SELECT name, dept_name, salary
FROM ranked
WHERE rk = 1;
```

与派生表结果相同，但有三个优势：

| 优势 | 说明 |
|---|---|
| 阅读顺序 | 先定义后使用，符合从上往下的阅读习惯 |
| 可重复引用 | 派生表只能出现一次，CTE 可在后续语句中多次使用 |
| 可叠加 | 多个 CTE 用逗号分隔，逐层构建，避免深层嵌套 |

```sql
WITH a AS (...),
     b AS (SELECT * FROM a WHERE ...)
SELECT * FROM b;
```

### 9.9 书写细节：表前缀与引号

**表前缀**：给表起别名后，所有列都应带前缀（`e.salary`）。单表时省略不报错，**一旦涉及 JOIN，无前缀的同名列会直接报错** `Column 'x' in field list is ambiguous`。统一带前缀可免去这一类问题。

**引号分三种，用途不同**：

| 符号 | 名称 | 用途 | 示例 |
|---|---|---|---|
| `'...'` | 单引号 | 字符串常量 | `WHERE name = '张三'` |
| `` `...` `` | 反引号 | 标识符（表名、列名、别名），含中文或特殊字符时必需 | ``AS `平均工资` `` |
| `"..."` | 双引号 | 标准 SQL 中为标识符，MySQL 默认当字符串，**不要依赖** | — |

用单引号做别名在 MySQL 能通过，但标准 SQL 不允许，换数据库会失败。

**全角标点导致的报错**：中文输入法下的 `；`（U+FF1B）、`，`（U+FF0C）不是 SQL 语法的一部分，会引发：

```
ERROR 1064 (42000): You have an error in your SQL syntax ... near '；'
```

报错中的字符常显示为乱码，难以辨认。**遇到 `ERROR 1064` 且附近文本看似正常时，优先检查标点是否为中文输入法打出。** 注释中的全角标点无害，只影响代码部分的标点。

## 10. pandas 与数据清洗

### 10.1 基本概念

`DataFrame` 是二维表（有行名、列名），`Series` 是单列或单行的一维数据。`df["列名"]` 得到 `Series`，`df[["列A", "列B"]]` 得到 `DataFrame`（注意双层方括号）。

```python
import pandas as pd

df = pd.read_csv("data/raw.csv")          # 读 CSV
df.to_csv("data/clean.csv", index=False)  # 写出，index=False 表示不写行号
```

`pd.read_csv` 会自动推断每列类型。推断失败时，整列退化为字符串——这是数据探查要发现的第一类问题。

### 10.2 探查四件套

```python
print(df.head(10))       # 前 10 行，看数据长什么样
print(df.info())         # 行数、列数、每列类型、非空值数量
print(df.isna().sum())   # 每列缺失值个数
print(df.describe())     # 数值列的 count/mean/std/min/25%/50%/75%/max
```

**读 `info()` 的关键在 Dtype 一列**：本该是数字的列显示 `str`，说明这列混进了文本（如 `¥1200`、`1,234.56`），后面的求和、平均全部无法进行。

**`describe()` 只统计数值列。** 某列该出现却没出现，说明它没被识别成数字。这条可作口诀：**`describe()` 里缺了谁，谁就有问题。**

整数列出现缺失值后，类型会变成 `float64`（整数没有 `NaN` 的表示），这也是一个信号。

### 10.3 按规则筛异常

统计类输出只能回答「缺多少」「有几种」，看不出「这一行多了个空格」这类问题——`"张伟"` 与 `" 张伟 "` 是两个不同的值，`value_counts()` 各列一行，肉眼容易漏。

**探查的第二步是写筛选条件，让代码数**：

```python
mask = df["amount"].astype(str).str.contains("¥", regex=False)  # 1. 写条件
print(mask.sum())                                                # 2. 数几个
print(df[mask].head())                                           # 3. 看具体行
```

第 3 步不能省：条件可能写错（数据里是全角 `￥` 而非半角 `¥`），数字为 0 时要先怀疑条件本身。

常用筛选模式：

| 目标 | 写法 |
|---|---|
| 含某字符 | `df["列"].astype(str).str.contains("x", regex=False)` |
| 首尾有空格 | `df["列"].astype(str).str.strip() != df["列"].astype(str)` |
| 无法转数字 | `pd.to_numeric(s, errors="coerce").isna()` |
| 无法转日期 | `pd.to_datetime(s, errors="coerce", format="mixed").isna()` |

**`errors="coerce"` 是数据清洗的核心参数**：转换失败不抛异常，而是变成空值，从而能把「哪些不能处理」筛出来。

**分类统计，不要只算总数。** 同一类问题的不同成因，处理方式不同，数字必须分开：

```python
raw_na    = df["order_date"].isna().sum()                                  # 本来就空
parsed_na = pd.to_datetime(df["order_date"], errors="coerce", format="mixed").isna().sum()  # 转换失败
invalid   = parsed_na - raw_na                                              # 有值但写错
```

空值可填可删；写错的值（`2024-13-45`）只能删或标记，不能推断。

**`format="mixed"` 不能省。** pandas 默认假设整列日期格式统一，遇到 `2024-01-05` 与 `2024/1/5` 混排时会大量误判。实测同一列数据：不指定 `format` 时失败 68 个，指定 `format="mixed"` 后失败 15 个（10 空 + 5 非法），后者才是真实情况。**数字看着离谱时，先怀疑参数没配对，而不是数据太脏。**

### 10.4 pandas 3.x 的类型变化：`object` → `str`

pandas 2 之前，字符串列的 dtype 是 `object`；pandas 3.0 起改为 `str`（`StringDtype`）。**判断字符串列时写 `dtype == "object"` 在 3.x 下永远为假**，条件不进入、函数什么都不做，且不报任何错。

```python
from pandas.api.types import is_string_dtype

if is_string_dtype(df[col]):     # 2.x 与 3.x 均可用
    ...
```

| 写法 | 在 pandas 3 的结果 |
|---|---|
| `dtype == "object"` | 永远 False，静默失效 |
| `dtype == "str"` | True，但 2.x 下失效 |
| `is_string_dtype(...)` | 正确，跨版本兼容 |
| `select_dtypes(include="object")` | 仍包含 str 列，但触发 DeprecationWarning |

网上多数教程仍为 pandas 2 时代写法，直接照抄会得到「不报错、不生效」的结果。**遇到代码无异常但结果未变，先查该 API 在当前版本的行为。**

### 10.5 `NaN` 的比较陷阱

**`NaN != NaN` 的结果是 `True`。** 缺失值自己与自己都不相等，因此任何涉及比较、计数、去重的操作，只要数据里有缺失值，结果都会被污染。

```python
s = df["customer_name"]
(s.astype(str).str.strip() != s.astype(str)).sum()       # 错误：把 NaN 也算成"有空格"
(s.notna() & (s.astype(str).str.strip() != s.astype(str))).sum()  # 正确：先排除缺失
```

实测某列 8 行带空格、5 行缺失时，前一种写法返回 13，后一种返回 8。**处理完清洗函数后再用错误写法验证，会得到"还剩 5 行没清干净"的假象**，而实际上那 5 行是缺失值。

规则只有一条：**做任何比较、计数、去重之前，先确认这一列有没有缺失值；有，就先 `notna()` 排除或 `fillna()` 填充。**

这与 SQL 中的 `NULL` 是同一问题的两面：

| 语言 | 表达式 | 结果 |
|---|---|---|
| SQL | `NULL = NULL` | `NULL`（不为真） |
| Python | `float('nan') != float('nan')` | `True` |
| Python | `float('nan') == float('nan')` | `False` |

两边都不能直接比较，都必须用专门的判空方法（SQL 的 `IS NULL`、pandas 的 `isna()` / `notna()`）。

`df.drop_duplicates()` 与 `Series.duplicated()` 默认把多个 `NaN` 视为彼此重复，统计重复数量时同样要先排除缺失值再判断。

### 10.6 清洗函数的结构

每个清洗函数遵循同一模式：

```python
def strip_whitespace(df: pd.DataFrame) -> pd.DataFrame:
    """去掉所有字符串列的首尾空格。"""
    new_df = df.copy()
    for col in new_df.columns:
        if is_string_dtype(new_df[col]):
            new_df[col] = new_df[col].str.strip()
    return new_df
```

四条约定：

1. **`df.copy()`，不改传入的原始数据。** 每步产出新表，出错时能回退到上一步
2. **一个函数只做一件事。** 去空格、转类型、填缺失各自独立，便于单独测试与组合
3. **`.str` 是字符串列的专用访问器**，`df[col].str.strip()` 对整列逐元素生效，等价于对每个值调用 `value.strip()`，且自动跳过 `NaN`
4. **返回值类型一致**，始终是 `DataFrame`，方便链式组合

### 10.7 清洗顺序

顺序固定，不能随意调换：

```
1. 文本格式（去空格、统一大小写/写法）
2. 类型转换（日期、金额转成正确类型）
3. 缺失值处理
4. 重复值处理
5. 异常值处理
```

原因：

- **去空格必须在去重之前**：`"张伟"` 与 `" 张伟 "` 是两个不同字符串，先去重则重复不会被发现
- **类型转换必须在缺失处理之前**：金额是字符串时，无法用数值条件判断「是否异常大」
- **缺失值必须在去重之前**：`NaN` 会被 `duplicated()` 视为彼此重复，先清缺失可避免误删

**顺序错一步，后续结果全错，且不会报错。** 这是数据清洗中最难排查的一类问题。

### 10.8 每步都要做前后校验

```python
def count_spaces(d):
    s = d["customer_name"]
    return (s.notna() & (s.astype(str).str.strip() != s.astype(str))).sum()

print("处理前:", count_spaces(df))
print("处理后:", count_spaces(after))
```

清洗函数如果没有这种校验，错了会一直错下去，直到报告里数字对不上才发现。**校验的意义在于把「静默失败」变成「立刻可见」**——`is_string_dtype` 写错那次，正是因为做了前后对比（13 → 13），才发现函数根本没执行。
