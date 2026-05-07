# SpatialTemporalFusion

[English README](./README_EN.md)

基于 ENVI/IDL 的时空融合工具代码集合，包含 4 种典型时空融合算法：

- STARFM
- ESTARFM
- FSDAF
- Fit-FC

这份仓库整理自你提供的 `blending-code1-2.zip`，原始使用说明来自陈晋课题组页面：
[时空融合集合工具](https://www.chen-lab.club/?page_id=18952&post_type=products)

## 许可协议

本仓库采用 [BSD 3-Clause License](./LICENSE)。

## 仓库内容

当前仓库包含以下 IDL 源码文件：

- `spatiotemporalblending.pro`：GUI 主程序与流程调度
- `starfm_fileinput.pro`：STARFM
- `estarfm_fast.pro`：ESTARFM
- `fsdaf_fileinput.pro`：FSDAF
- `fitfc_fileinput.pro`：Fit-FC
- `Cutimages.pro`：裁切、重投影、重采样等预处理
- `getdata.pro`：影像读取辅助函数

## 功能概述

根据原始说明页面，这个工具基于 IDL 开发，并集成了以下方法：

- STARFM (Gao et al., 2006)
- ESTARFM (Zhu et al., 2010)
- FSDAF (Zhu et al., 2016)
- Fit-FC (Wang et al., 2018)

1.2 版本的更新重点包括：

- 内置影像裁切预处理模块
- 自动完成转投影、重采样、裁切等预处理操作
- 修正输出影像的地理坐标信息

## 运行环境

- ENVI + IDL Classic
- 能被 ENVI 正常读取的遥感影像

原始页面建议把编译后的 `spatiotemporalfusion1.2.sav` 放到 ENVI Classic 的 `save_add` 目录中运行；当前仓库提供的是 `.pro` 源码，因此更适合直接在 IDL/ENVI 环境中编译或加载后运行。

## 使用步骤

结合原始说明页面和源码，推荐流程如下：

1. 将本仓库中的 `.pro` 文件放到 ENVI/IDL 可访问路径。
2. 打开 ENVI + IDL。
3. 在 IDL 控制台编译相关 `.pro` 文件，或确保当前目录可直接调用程序。
4. 在 IDL 控制台运行：

```idl
spatiotemporalblending
```

5. 在图形界面中：
   - 先导入粗分辨率影像时间序列
   - 在左侧列表中选中某个已有粗分辨率影像
   - 为该时刻添加对应的细分辨率影像，形成配对
   - 选择融合方法
   - 填写参数
   - 指定输出目录
   - 点击 `Run`
6. 当 IDL 控制台显示 `finished!` 时，表示处理完成。

## 输入数据要求

### 配对要求

- STARFM、FSDAF、Fit-FC：需要 1 对粗/细分辨率基准影像，外加至少 1 景待预测时刻的粗分辨率影像
- ESTARFM：需要 2 对粗/细分辨率基准影像，外加至少 1 景待预测时刻的粗分辨率影像

### 空间关系要求

根据原始说明：

- 粗分辨率影像的地理覆盖范围应超过细分辨率影像
- 如果影像具备地理投影信息，程序会尝试自动执行裁切、重投影、重采样等预处理
- 如果缺少地理投影信息，需要自行保证粗细分辨率影像在行列数上满足严格整数比

### 格式建议

- 优先使用 ENVI 可稳定读取的标准格式
- 如果 TIFF 读取不稳定，建议先转换为 ENVI 标准格式再运行
- 尽量避免中文路径

## 参数建议

原始说明页给出的经验设置如下，可作为初始尝试：

- `Number of Classes`：一般设为 5-7；STARFM 可设置更大，如 25
- `Number of Similar Pixels`：通常取粗细分辨率比值 `R * 1.5` 后向上取整
- `Window size (half width)`：通常取 `(R * 1.5) / 2` 后向上取整
- `Min value / Max value`：按数据范围设置，例如 `0-1`、`0-255` 等

示例：

- 如果粗细分辨率比值为 8（如常见 MODIS-Landsat 组合），则：
  - `Number of Similar Pixels` 可先设为 12
  - `Window size (half width)` 可先设为 6

## 常见问题

### 1. `Add Fine Image` 没反应

需要先在左侧列表中选中一景粗分辨率影像，再点击 `Add Fine Image`。

### 2. 控制台提示 `No coarse images require downscale`

这通常表示当前输入中没有待预测时刻的粗分辨率影像。请确认：

- 除基准配对影像外，是否还加入了至少 1 景待降尺度的粗分辨率影像
- 对 ESTARFM，是否已提供 2 对基准影像，且粗分辨率输入总数至少为 3 景

### 3. 报错 `Result dimensions must be integer factor of original dimensions`

通常表示粗细分辨率影像的行列数比例不是严格整数比。以 Landsat-MODIS 为例，常见做法是先把 MODIS 重采样到 240m、480m、960m、990m 等能与高分影像形成严格整数比的分辨率，再检查行列数是否也严格匹配。

### 4. 程序运行后无输出或输出异常

建议优先检查：

- 输入文件是否能被 ENVI 正常打开
- 数据类型、波段数、存储顺序是否合理
- 路径中是否包含中文
- 控制台是否存在读取数据相关报错

## 参考文献

1. Gao, F., Masek, J., Schwaller, M., Hall, F. On the blending of the Landsat and MODIS surface reflectance: Predicting daily Landsat surface reflectance. IEEE Transactions on Geoscience and Remote Sensing, 2006, 44: 2207-2218.
2. Zhu, X., Chen, J., Gao, F., Chen, X., Masek, J. G. An enhanced spatial and temporal adaptive reflectance fusion model for complex heterogeneous regions. Remote Sensing of Environment, 2010, 114: 2610-2623.
3. Zhu, X., Helmer, E. H., Gao, F., et al. A flexible spatiotemporal method for fusing satellite images with different resolutions. Remote Sensing of Environment, 2016, 172: 165-177.
4. Wang, Q., Atkinson, P. M. Spatio-temporal fusion for daily Sentinel-2 images. Remote Sensing of Environment, 2018, 204: 31-42.
5. Zhou, J., Chen, J., Chen, X., Zhu, X., Qiu, Y., Song, H., Rao, Y., Zhang, C., Cao, X., Cui, X. Sensitivity of six typical spatiotemporal fusion methods to different influential factors: A comparative study for a normalized difference vegetation index time series reconstruction. Remote Sensing of Environment, 2021, 252: 112130.

## 说明

本仓库是对现有 ENVI/IDL 源码的整理与备份，便于在 GitHub 上保存、共享和补充文档。算法实现与原始方法说明请以原作者代码和原始页面为准。
