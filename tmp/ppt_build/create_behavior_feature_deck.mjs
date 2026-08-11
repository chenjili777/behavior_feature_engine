import fs from "node:fs/promises";
import { Presentation, PresentationFile } from "@oai/artifact-tool";
import { buildSlide02 } from "./layouts/slide-02.mjs";
import { buildSlide12 } from "./layouts/slide-12.mjs";
import { buildSlide13 } from "./layouts/slide-13.mjs";
import { buildSlide17 } from "./layouts/slide-17.mjs";
import { buildSlide19 } from "./layouts/slide-19.mjs";

const TMP_DIR = "/Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/tmp/ppt_build";
const FINAL_PPTX = "/Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/ppt/自动化行为埋点特征生成模块_逻辑与关键技术.pptx";
const PREVIEW_DIR = `${TMP_DIR}/rendered_from_artifact`;

async function writeBlob(path, blob) {
  await fs.writeFile(path, new Uint8Array(await blob.arrayBuffer()));
}

function notes(slide, lines) {
  slide.speakerNotes.textFrame.setText(lines.join("\n"));
  slide.speakerNotes.setVisible(true);
}

async function main() {
  await fs.mkdir(TMP_DIR, { recursive: true });
  await fs.mkdir(PREVIEW_DIR, { recursive: true });
  await fs.mkdir("/Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/ppt", { recursive: true });

  const deck = Presentation.create({
    slideSize: { width: 1280, height: 720 },
  });

  const s1 = buildSlide02(deck, {
    title: "自动化行为埋点特征生成",
    title2: "逻辑与关键技术",
    title3: "把事件流\n连续转成\n可复现特征",
  });
  notes(s1, [
    "[Sources]",
    "- 本页概念基于本地模块 README、事件注册表和特征模板设计。",
    "- /Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/README.md",
  ]);

  const s2 = buildSlide13(deck, {
    footer1: "2",
    title: "框架把埋点治理、模板和产出解耦",
    body1: {
      titleGoesHere: "事件注册",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        "\n常规与特殊分层；别名、语义组、口径可维护。",
    },
    body2: {
      titleGoesHere: "特征模板",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        "\n用 count、recency、rate 等模板批量生成字段。",
    },
    body3: {
      titleGoesHere: "SQL 编译",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        "\n按 run_date / run_hour 编译日级与小时级 SQL。",
    },
    body4: {
      titleGoesHere: "质量血缘",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        "\n同步输出校验 SQL 和字段来源清单。",
    },
  });
  notes(s2, [
    "[Sources]",
    "- /Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/configs/event_registry.json",
    "- /Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/configs/feature_spec.json",
    "- /Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/behavior_feature_engine/sql_compiler.py",
  ]);

  const s3 = buildSlide19(deck, {
    footer1: "3",
    title: "特殊行为让特征更接近真实意图",
    body1: {
      topic: "单点特殊行为不直接等于因果，组合计算才有解释力。",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        " 比如点击后退出、支付页退出、长停留未提交，能把“做了什么”推进到“可能为什么”。",
    },
    stat1: "5类",
    stat2: "8个",
    stat3: "360个",
    body2: "语义信号\n意图 / 摩擦 / 沉浸\n犹豫 / 流失",
    body3: "组合模板\n常规行为 × 特殊行为",
    body4: "默认字段\n覆盖日级与小时级窗口",
  });
  notes(s3, [
    "[Sources]",
    "- 5 类语义信号来自 event_registry.json 的 semantic_groups。",
    "- 8 个组合模板来自 feature_spec.json 的 combined_features。",
    "- 360 个默认字段来自本地编译产物 behavior_features_lineage_daily_20260810.json。",
  ]);

  const s4 = buildSlide17(deck, {
    footer1: "4",
    title: "连续链路围绕 feature_time 防泄漏运行",
    label1: "统一事件",
    label2: "模板编译",
    label3: "校验归档",
    body1: {
      titleHere: "明细 + 时长表",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        "\n过滤系统噪声，按用户、时间、session 标准化。",
    },
    body2: {
      titleHere: "日级 + 小时级",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        "\n沉淀 1d / 7d / 30d，小时级追踪高价值信号。",
    },
    body3: {
      titleHere: "SQL + 血缘",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        "\n调度器只需传入日期和小时，产物可回放。",
    },
  });
  notes(s4, [
    "[Sources]",
    "- /Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/behavior_feature_engine/sql_compiler.py",
    "- /Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/scripts/compile_features.sh",
    "- /Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/docs/连续自动化运行方案.md",
  ]);

  const s5 = buildSlide12(deck, {
    footer1: "5",
    title: "关键技术让自动化可控",
    body1: {
      topic: "技术重点不是堆字段，而是让定义、时间边界、SQL 产出和质量校验都可复用、可审计、可回放。",
      loremIpsumDolorSitAmetConsecteturAdipiscing: "",
    },
    body2: {
      titleGoesHere: "配置驱动",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        "\n新增行为只改 registry/spec，不改主逻辑。",
    },
    body3: {
      titleGoesHere: "窗口一致",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        "\n所有特征使用 [feature_time-window, feature_time)。",
    },
    body4: {
      titleGoesHere: "组合事件",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        "\n支持 A 后 N 秒内发生 B，或 A 后未发生 B。",
    },
    body5: {
      titleGoesHere: "质量闭环",
      loremIpsumDolorSitAmetConsecteturAdipiscing:
        "\n空值、零值、均值、实体数自动检查。",
    },
  });
  notes(s5, [
    "[Sources]",
    "- /Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/configs/feature_spec.json",
    "- /Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/behavior_feature_engine/sql_compiler.py",
    "- /Users/mytool/tim的文稿/AI数据/自动化行为埋点特征生成模块/docs/特征质量与防泄漏.md",
  ]);

  for (const [index, slide] of deck.slides.items.entries()) {
    const stem = `slide-${String(index + 1).padStart(2, "0")}`;
    await writeBlob(`${PREVIEW_DIR}/${stem}.png`, await deck.export({ slide, format: "png", scale: 1 }));
    await fs.writeFile(`${PREVIEW_DIR}/${stem}.layout.json`, await (await slide.export({ format: "layout" })).text());
  }
  await writeBlob(`${PREVIEW_DIR}/montage.webp`, await deck.export({ format: "webp", montage: true, scale: 1 }));

  const sourceNotes = [
    "Deck source notes",
    "",
    "All content is derived from local project artifacts created for the automated behavior tracking feature module.",
    "No external web sources or external image assets were used.",
    "",
    "Local sources:",
    "- README.md",
    "- configs/event_registry.json",
    "- configs/feature_spec.json",
    "- behavior_feature_engine/sql_compiler.py",
    "- scripts/compile_features.sh",
    "- docs/连续自动化运行方案.md",
    "- docs/特征质量与防泄漏.md",
    "- build/sql/behavior_features_lineage_daily_20260810.json",
  ].join("\n");
  await fs.writeFile(`${TMP_DIR}/source-notes.txt`, sourceNotes);

  const pptx = await PresentationFile.exportPptx(deck);
  await pptx.save(FINAL_PPTX);
  console.log(FINAL_PPTX);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
