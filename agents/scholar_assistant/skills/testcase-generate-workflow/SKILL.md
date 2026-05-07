---
name: testcase-generate-workflow
description: "自动化测试用例生成工作流。输入设计文档(Word/Markdown)，自动完成需求分析、规则提取、用例匹配，最后生成特性原子能力和实现原子能力两套测试用例。触发条件：用户要求从设计文档生成测试用例，或需要执行完整的测试分析流程。"
---

# 测试用例生成工作流 (TestCase Generate Workflow)

自动化测试用例生成完整流程，支持断点续传，跨平台支持（Windows/Linux/macOS）。

## 工作流程概览

```
输入: 设计文档 (Word/Markdown)
  │
  ├─[阶段1: 需求分析]─ requirement_analyst
  │   ├─ 1.1 需求格式化 (word-to-markdown + requirement-document-preprocessor)
  │   ├─ 1.2 客户问题识别 (requirement-analysis-decomposition)
  │   ├─ 1.3 术语替换 (term-dictionary)
  │   ├─ 1.4 规则拆分 (rule-split)
  │   ├─ 1.5 用例提取 (usecase-extraction)
  │   └─ 1.6 用例规则匹配 (usecase-rule-matcher)
  │
  └─[阶段2: 测试用例生成]─ test_designer
      ├─ 分支1: 特性原子能力测试用例
      │   ├─ 2.1.1 feature-tree-atomic-extraction
      │   ├─ 2.1.2 feature-atomic-ibo-filler
      │   ├─ 2.1.3 feature-tree-testpoint-generation
      │   └─ 2.1.4 testpoint-to-testcase
      │
      └─ 分支2: 实现原子能力测试用例
          ├─ 2.2.1 implementation-atomic-capability-extractor
          ├─ 2.2.2 interface-ibo-filler
          ├─ 2.2.3 interface-testpoint-generation
          └─ 2.2.4 testpoint-to-testcase
```

## 快速开始

### 1. 初始化任务

告诉用户需要提供设计文档路径，然后执行：

1. 生成任务ID：`TCW-{YYYYMMDD}-{HHMMSS}-{随机6位}`
2. 创建任务文件夹：`{任务ID}/`
3. 复制输入文档到任务文件夹
4. 创建任务记录文件：`{任务ID}/任务记录.json`

### 2. 任务记录文件模板

```json
{
  "taskId": "TCW-20260507-143000-ABC123",
  "createdAt": "2026-05-07T14:30:00+08:00",
  "status": "in_progress",
  "currentStep": null,
  "inputDocument": "/path/to/design.docx",
  "documentType": "word",
  "steps": {
    "1.1_doc_conversion": {"status": "pending", "output": null},
    "1.1_preprocessing": {"status": "pending", "output": null},
    "1.2_problem_identification": {"status": "pending", "output": null},
    "1.3_term_replacement": {"status": "pending", "output": null},
    "1.4_rule_split": {"status": "pending", "output": null},
    "1.5_usecase_extraction": {"status": "pending", "output": null},
    "1.6_usecase_rule_matching": {"status": "pending", "output": null},
    "2.1.1_feature_atomic_extraction": {"status": "pending", "output": null},
    "2.1.2_feature_atomic_ibo": {"status": "pending", "output": null},
    "2.1.3_feature_testpoint": {"status": "pending", "output": null},
    "2.1.4_feature_testcase": {"status": "pending", "output": null},
    "2.2.1_impl_atomic_extraction": {"status": "pending", "output": null},
    "2.2.2_impl_atomic_ibo": {"status": "pending", "output": null},
    "2.2.3_interface_testpoint": {"status": "pending", "output": null},
    "2.2.4_interface_testcase": {"status": "pending", "output": null}
  },
  "outputs": {
    "doc_md": null,
    "requirements_md": null,
    "sub_problems_5w2h_json": null,
    "sub_problems_json": null,
    "sub_problems_5w2h_replaced_json": null,
    "sub_problems_replaced_json": null,
    "l3_rules_json": null,
    "l4_rules_json": null,
    "usecase_json": null,
    "usecase_with_rule_json": null,
    "feature_atomic_json": null,
    "feature_atomic_ibo_json": null,
    "logic_testpoint_json": null,
    "logic_testcase_json": null,
    "implementation_atomic_json": null,
    "implementation_atomic_ibo_json": null,
    "interface_testpoint_json": null,
    "interface_testcase_json": null
  },
  "errors": []
}
```

## 详细步骤说明

### 阶段1: 需求分析

执行者：`requirement_analyst`

#### 1.1 需求格式化

| 步骤 | 输入 | 处理 | 输出 |
|------|------|------|------|
| 1.1.1 文档转换 | design.docx | word-to-markdown skill | doc.md |
| 1.1.2 预处理 | doc.md | requirement-document-preprocessor skill | requirements.md |

**Task 调用**：
```
Task(description="步骤1.1.1: Word转Markdown",
     prompt="使用 word-to-markdown skill 将 {任务ID}/design.docx 转换为 doc.md",
     subagent_type="requirement_analyst")

Task(description="步骤1.1.2: 需求预处理",
     prompt="使用 requirement-document-preprocessor skill 处理 {任务ID}/doc.md，输出 requirements.md",
     subagent_type="requirement_analyst")
```

#### 1.2 客户问题识别

| 步骤 | 输入 | 处理 | 输出 |
|------|------|------|------|
| 1.2 | requirements.md | requirement-analysis-decomposition skill | sub_problems_5w2h.json, sub_problems.json |

**Task 调用**：
```
Task(description="步骤1.2: 客户问题识别",
     prompt="使用 requirement-analysis-decomposition skill 处理 {任务ID}/requirements.md，输出 sub_problems_5w2h.json 和 sub_problems.json",
     subagent_type="requirement_analyst")
```

#### 1.3 术语替换

| 步骤 | 输入 | 处理 | 输出 |
|------|------|------|------|
| 1.3 | sub_problems_5w2h.json, sub_problems.json | term-dictionary skill | sub_problems_5w2h_replaced.json, sub_problems_replaced.json |

**Task 调用**：
```
Task(description="步骤1.3: 术语替换",
     prompt="使用 term-dictionary skill 处理 {任务ID}/sub_problems_5w2h.json 和 sub_problems.json，输出替换后的文件",
     subagent_type="requirement_analyst")
```

#### 1.4 规则拆分

| 步骤 | 输入 | 处理 | 输出 |
|------|------|------|------|
| 1.4 | sub_problems_5w2h_replaced.json | rule-split skill | l3_rules.json, l4_rules.json |

**Task 调用**：
```
Task(description="步骤1.4: 规则拆分",
     prompt="使用 rule-split skill 从 {任务ID}/sub_problems_5w2h_replaced.json 提取规则，输出 l3_rules.json 和 l4_rules.json",
     subagent_type="requirement_analyst")
```

#### 1.5 用例提取

| 步骤 | 输入 | 处理 | 输出 |
|------|------|------|------|
| 1.5 | sub_problems_5w2h_replaced.json | usecase-extraction skill | usecase.json |

**Task 调用**：
```
Task(description="步骤1.5: 用例提取",
     prompt="使用 usecase-extraction skill 从 {任务ID}/sub_problems_5w2h_replaced.json 提取用例，输出 usecase.json",
     subagent_type="requirement_analyst")
```

#### 1.6 用例规则匹配

| 步骤 | 输入 | 处理 | 输出 |
|------|------|------|------|
| 1.6 | usecase.json, l3_rules.json+l4_rules.json | usecase-rule-matcher skill | usecase_with_rule.json |

**Task 调用**：
```
Task(description="步骤1.6: 用例规则匹配",
     prompt="使用 usecase-rule-matcher skill 处理 {任务ID}/usecase.json 和规则文件，输出 usecase_with_rule.json",
     subagent_type="requirement_analyst")
```

---

### 阶段2: 测试用例生成

执行者：`test_designer`

**注意**：以下两个分支可以并行执行

#### 分支1: 特性原子能力测试用例

| 步骤 | 输入 | 处理 | 输出 |
|------|------|------|------|
| 2.1.1 | doc.md | feature-tree-atomic-extraction skill | feature_atomic.json |
| 2.1.2 | feature_atomic.json, doc.md, l3_rules.json | feature-atomic-ibo-filler skill | feature_atomic_ibo.json |
| 2.1.3 | feature_atomic_ibo.json | feature-tree-testpoint-generation skill | logic_testpoint.json |
| 2.1.4 | logic_testpoint.json | testpoint-to-testcase skill | logic_testcase.json |

**Task 调用**：
```
Task(description="步骤2.1.1: 特性原子能力提取",
     prompt="使用 feature-tree-atomic-extraction skill 处理 {任务ID}/doc.md，输出 feature_atomic.json",
     subagent_type="test_designer")

Task(description="步骤2.1.2: 特性原子能力IBO填充",
     prompt="使用 feature-atomic-ibo-filler skill 处理 {任务ID}/feature_atomic.json、doc.md、l3_rules.json，输出 feature_atomic_ibo.json",
     subagent_type="test_designer")

Task(description="步骤2.1.3: 逻辑测试点生成",
     prompt="使用 feature-tree-testpoint-generation skill 处理 {任务ID}/feature_atomic_ibo.json，输出 logic_testpoint.json",
     subagent_type="test_designer")

Task(description="步骤2.1.4: 逻辑测试用例生成",
     prompt="使用 testpoint-to-testcase skill 处理 {任务ID}/logic_testpoint.json，输出 logic_testcase.json",
     subagent_type="test_designer")
```

#### 分支2: 实现原子能力测试用例

| 步骤 | 输入 | 处理 | 输出 |
|------|------|------|------|
| 2.2.1 | doc.md | implementation-atomic-capability-extractor skill | 实现原子能力和接口的json文件 implementation_atomic.json |
| 2.2.2 | doc.md, implementation_atomic.json | interface-ibo-filler skill | implementation_atomic_ibo.json |
| 2.2.3 | implementation_atomic_ibo.json, l3_rules.json | interface-testpoint-generation skill | 处理实现原子能力填充结果和规则提取结果，输出interface_testpoint.json |
| 2.2.4 | interface_testpoint.json | testpoint-to-testcase skill | interface_testcase.json |

**Task 调用**：
```
Task(description="步骤2.2.1: 实现原子能力提取",
     prompt="使用 implementation-atomic-capability-extractor skill 处理 {任务ID}/doc.md，生成实现原子能力和接口的json文件 {任务ID}/implementation_atomic.json",
     subagent_type="test_designer")

Task(description="步骤2.2.2: 实现原子能力IBO填充",
     prompt="使用 interface-ibo-filler skill 处理 {任务ID}/doc.md 和 {任务ID}/implementation_atomic.json，生成 {任务ID}/implementation_atomic_ibo.json",
     subagent_type="test_designer")

Task(description="步骤2.2.3: 接口测试点生成",
     prompt="使用 interface-testpoint-generation skill 处理实现原子能力填充结果 {任务ID}/implementation_atomic_ibo.json 和规则提取结果 {任务ID}/l3_rules.json，输出 {任务ID}/interface_testpoint.json",
     subagent_type="test_designer")

Task(description="步骤2.2.4: 接口测试用例生成",
     prompt="执行 testpoint-to-testcase skill 处理 {任务ID}/interface_testpoint.json，得到 {任务ID}/interface_testcase.json",
     subagent_type="test_designer")
```

---

## 断点续传支持

### 续传检查流程

1. 读取 `{任务ID}/任务记录.json`
2. 遍历 `steps` 中所有步骤状态
3. 对于每个 `status: "pending"` 的步骤，执行该步骤
4. 对于 `status: "in_progress"` 的步骤，检查其输出文件是否存在：
   - 存在且完整：标记为 `completed`，继续下一步
   - 不存在或不完整：重新执行该步骤

### 续传决策树

```
开始续传
  │
  ├─ 读取 任务记录.json
  │
  ├─ 遍历 steps
  │   │
  │   ├─ status = "completed" → 跳过
  │   │
  │   ├─ status = "in_progress"
  │   │   ├─ 输出文件存在? → 标记completed，继续
  │   │   └─ 输出文件不存在? → 重新执行
  │   │
  │   └─ status = "pending" → 执行
  │
  └─ 所有步骤处理完毕 → 任务完成
```

---

## 目录结构

```
{任务ID}/
├── 任务记录.json
├── 设计文档源文件（如 design.docx）
├── doc.md                           # 原始文档(markdown格式)
├── requirements.md                  # 预处理后的需求文档
├── sub_problems_5w2h.json           # 5W2H子问题
├── sub_problems.json                # 子问题
├── sub_problems_5w2h_replaced.json  # 术语替换后的5W2H子问题
├── sub_problems_replaced.json       # 术语替换后的子问题
├── rules.json                       # 合并后的规则文件(l3+l4)
├── l3_rules.json                    # L3级规则
├── l4_rules.json                    # L4级规则
├── usecase.json                     # 用例
├── usecase_with_rule.json           # 带规则的用例
├── feature_atomic.json              # 特性原子能力
├── feature_atomic_ibo.json          # 特性原子能力IBO填充
├── logic_testpoint.json             # 逻辑测试点
├── logic_testcase.json              # 逻辑测试用例
├── implementation_atomic.json       # 实现原子能力
├── implementation_atomic_ibo.json   # 实现原子能力IBO填充
├── interface_testpoint.json         # 接口测试点
└── interface_testcase.json          # 接口测试用例
```

---

## 产物清单

| 产物 | 描述 | 所属阶段 |
|------|------|----------|
| `doc.md` | 原始文档转换后的markdown | 1.1 |
| `requirements.md` | 预处理后的需求文档 | 1.1 |
| `sub_problems_5w2h.json` | 5W2H格式子问题 | 1.2 |
| `sub_problems.json` | 结构化子问题 | 1.2 |
| `sub_problems_5w2h_replaced.json` | 术语替换后的5W2H问题 | 1.3 |
| `sub_problems_replaced.json` | 术语替换后的子问题 | 1.3 |
| `l3_rules.json` | L3级业务规则 | 1.4 |
| `l4_rules.json` | L4级业务规则 | 1.4 |
| `usecase.json` | 提取的用例 | 1.5 |
| `usecase_with_rule.json` | 用例规则匹配结果 | 1.6 |
| `feature_atomic.json` | 特性原子能力 | 2.1.1 |
| `feature_atomic_ibo.json` | 特性原子能力IBO填充 | 2.1.2 |
| `logic_testpoint.json` | 逻辑测试点 | 2.1.3 |
| `logic_testcase.json` | 逻辑测试用例 | 2.1.4 |
| `implementation_atomic.json` | 实现原子能力 | 2.2.1 |
| `implementation_atomic_ibo.json` | 实现原子能力IBO填充 | 2.2.2 |
| `interface_testpoint.json` | 接口测试点 | 2.2.3 |
| `interface_testcase.json` | 接口测试用例 | 2.2.4 |

---

## 完整Task调用示例

以下是按顺序执行所有步骤的Task调用示例：

```
=== 初始化 ===
Task(description="初始化任务", prompt="创建任务文件夹和任务记录.json", subagent_type="general")

=== 阶段1 ===
Task(description="步骤1.1: 需求格式化", prompt="...", subagent_type="requirement_analyst")
Task(description="步骤1.2: 客户问题识别", prompt="...", subagent_type="requirement_analyst")
Task(description="步骤1.3: 术语替换", prompt="...", subagent_type="requirement_analyst")
Task(description="步骤1.4: 规则拆分", prompt="...", subagent_type="requirement_analyst")
Task(description="步骤1.5: 用例提取", prompt="...", subagent_type="requirement_analyst")
Task(description="步骤1.6: 用例规则匹配", prompt="...", subagent_type="requirement_analyst")

=== 阶段2 (两分支可并行) ===
Task(description="分支1: 特性原子能力测试用例", prompt="...", subagent_type="test_designer")
Task(description="分支2: 实现原子能力测试用例", prompt="...", subagent_type="test_designer")
```

---

## 依赖Skills列表

| 阶段 | Skill名称 | 用途 |
|------|-----------|------|
| 1.1 | word-to-markdown | Word文档转Markdown |
| 1.1 | requirement-document-preprocessor | 需求文档预处理 |
| 1.2 | requirement-analysis-decomposition | 需求分析与分解 |
| 1.3 | term-dictionary | 术语字典替换 |
| 1.4 | rule-split | 规则拆分 |
| 1.5 | usecase-extraction | 用例提取 |
| 1.6 | usecase-rule-matcher | 用例规则匹配 |
| 2.1.1 | feature-tree-atomic-extraction | 特性原子能力提取 |
| 2.1.2 | feature-atomic-ibo-filler | 特性原子能力IBO填充 |
| 2.1.3 | feature-tree-testpoint-generation | 特性测试点生成 |
| 2.2.1 | implementation-atomic-capability-extractor | 实现原子能力提取 |
| 2.2.2 | interface-ibo-filler | 实现原子能力IBO填充 |
| 2.2.3 | interface-testpoint-generation | 接口测试点生成 |
| 2.1.4 / 2.2.4 | testpoint-to-testcase | 测试点转测试用例 |