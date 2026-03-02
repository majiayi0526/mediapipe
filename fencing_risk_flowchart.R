library(DiagrammeR)

grViz("\
digraph 青少年佩剑运动损伤风险智能评估系统流程图 {
  graph [
    layout = dot,
    rankdir = LR,
    fontname = \"SimHei\",
    fontsize = 16,
    labelloc = t,
    label = \"青少年佩剑运动损伤风险智能评估系统：完整方法流程图\",
    nodesep = 0.7,
    ranksep = 1.0,
    splines = ortho,
    overlap = false,
    pad = 0.4
  ]

  node [
    shape = box,
    style = \"rounded,filled\",
    fillcolor = \"#FFFFFF\",
    color = \"#2F4F4F\",
    penwidth = 1.5,
    fontname = \"SimHei\",
    fontsize = 11,
    margin = \"0.10,0.07\"
  ]

  edge [
    color = \"#4F4F4F\",
    penwidth = 1.2,
    arrowsize = 0.8
  ]

  A0 [label = \"项目开始\"]

  subgraph cluster_1 {
    label = \"模块一：数据采集与预处理\"
    color = \"#5B8FF9\"
    penwidth = 2.2
    style = \"rounded\"

    A1 [label = \"受控环境视频采集\\n12–18 岁青少年佩剑初学者及中级运动员；实战姿势 / 弓步；受控训练环境\"]
    A2 [label = \"视频质量控制\\n分辨率≥720p；帧率≥30fps；光照均匀；背景简洁\"]
    A3 [label = \"视频标准化预处理\\n格式统一为 MP4；裁剪出单次实战姿势 / 弓步动作片段\"]
  }

  subgraph cluster_2 {
    label = \"模块二：视觉感知（YOLOv8-Pose 骨骼提取）\"
    color = \"#61DDAA\"
    penwidth = 2.2
    style = \"rounded\"

    B1 [label = \"逐帧关键点检测\\n使用 YOLOv8-Pose 提取 COCO 17 个骨骼关键点和置信度\"]
    B2 [label = \"输出骨骼关键点数据\\n关键点坐标 + 置信度，保存为 JSON\"]
    B3 [label = \"骨骼关键点数据整理\\n关键点序列对齐与有效帧筛选，形成稳定输入\"]
  }

  subgraph cluster_3 {
    label = \"模块三：生物力学特征计算\"
    color = \"#65789B\"
    penwidth = 2.2
    style = \"rounded\"

    C1 [label = \"计算 19 类生物力学指标\\n关节角度；躯干稳定性；步幅与平衡；重心控制；手臂运用；整体协调\"]
    C2 [label = \"标注参考范围与异常\\n为每个指标附加标准参考范围和异常标记\"]
    C3 [label = \"生成结构化指标输入\\n将动作类型 + 19 项指标 + 关键时序特征整理为 JSON / 结构化文本\"]
  }

  subgraph cluster_4 {
    label = \"模块四：SFT 数据集构建（AI 基线 + 专家修正）\"
    color = \"#F6BD16\"
    penwidth = 2.2
    style = \"rounded\"

    D1 [label = \"通用大模型生成基线报告\\n根据指标数据自动生成四模块基线报告（错误定位→影响分析→潜在损伤机制→改进建议）\"]
    D2 [label = \"专家按模板深度校正\\n教练员 + 运动医学专家在四模块诊断模板下统一术语并补全因果链\"]
    D3 [label = \"整理为 SFT 训练样本\\n以 instruction + input + output 形式保存为 Alpaca JSON（LlamaFactory 所需格式）\"]
  }

  subgraph cluster_5 {
    label = \"模块五：SFT 训练\"
    color = \"#7262FD\"
    penwidth = 2.2
    style = \"rounded\"

    E1 [label = \"加载底座模型与 LoRA 配置\\n加载 Qwen2.5-7B；设置 LoRA 超参数（秩 r、alpha、dropout 等）\"]
    E2 [label = \"在 LlamaFactory 中运行 SFT 训练\\n使用交叉熵损失；训练 / 验证集划分；监控验证集损失并早停防止过拟合\"]
    E3 [label = \"得到 SFT 专用模型\\n获得具备四模块报告生成与基础因果推理能力的 Qwen2.5-7B+LoRA_SFT\"]
  }

  subgraph cluster_6 {
    label = \"模块六：DPO 数据集构建\"
    color = \"#78D3F8\"
    penwidth = 2.2
    style = \"rounded\"

    F1 [label = \"SFT 模型多样化生成候选报告\\n对同一指标输入，调整 temperature、top-p 生成 2–4 个候选报告\"]
    F2 [label = \"专家使用 Rubric 打分与排序\\n临床安全性（一票否决）；生物力学诊断准确性；因果链条完整性；干预建议可操作性\"]
    F3 [label = \"构建偏好对 (chosen, rejected)\\n总分差异 ≥2 的组成有效偏好对；差异＜2 视为平局并剔除\"]
  }

  subgraph cluster_7 {
    label = \"模块七：DPO 训练\"
    color = \"#9661BC\"
    penwidth = 2.2
    style = \"rounded\"

    G1 [label = \"以 SFT 模型为参考策略\\n将 SFT 模型作为 π_ref，保持基础行为不崩坏\"]
    G2 [label = \"执行 DPO 训练\\n基于偏好对优化策略模型，使输出更符合专家偏好\"]
    G3 [label = \"得到 SFT+DPO 专用模型\\n获得在风险判定、因果推理和建议可操作性上对齐专家的 Qwen2.5-7B+LoRA_DPO\"]
  }

  subgraph cluster_8 {
    label = \"模块八：系统集成与智能评估\"
    color = \"#F08BB4\"
    penwidth = 2.2
    style = \"rounded\"

    H1 [label = \"前端上传训练视频\\nGradio / Streamlit 本地原型界面\"]
    H2 [label = \"后端分析管线\\n视频 → 骨骼关键点 → 19 项生物力学指标 JSON\"]
    H3 [label = \"调用 SFT+DPO 模型推理\\n输入结构化指标，输出两层结构报告（总体风险等级 + 四模块因果链条）\"]
    H4 [label = \"结果展示与导出\\n在界面中显示评估报告，可导出为文本 / PDF 供教练使用\"]
  }

  subgraph cluster_9 {
    label = \"模块九：专家评估与统计分析\"
    color = \"#5AD8A6\"
    penwidth = 2.2
    style = \"rounded\"

    I1 [label = \"专家盲评系统输出\\n比较通用模型 + 提示词、SFT 模型、SFT+DPO 模型与专家独立评估\"]
    I2 [label = \"统计分析\\n配对检验评分差异；计算加权 Kappa / ICC 评估一致性\"]
    I3 [label = \"论文撰写与答辩准备\\n整理实验结果；撰写硕士论文；准备开题 / 预答辩 / 正式答辩材料\"]
  }

  Z [label = \"研究结束与应用推广\\n形成可在青少年击剑训练场景推广的损伤风险智能评估原型系统\"]

  { rank = same; A0; A1; A2; A3; B1; B2; B3; C1 }
  { rank = same; C2; C3; D1; D2; D3; E1; E2; E3 }
  { rank = same; F1; F2; F3; G1; G2; G3; H1; H2 }
  { rank = same; H3; H4; I1; I2; I3; Z }

  A0 -> A1 -> A2 -> A3 -> B1 -> B2 -> B3 -> C1 -> C2 -> C3 -> D1 -> D2 -> D3 -> E1 -> E2 -> E3 -> F1 -> F2 -> F3 -> G1 -> G2 -> G3 -> H1 -> H2 -> H3 -> H4 -> I1 -> I2 -> I3 -> Z
}
")
