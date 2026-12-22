import USGAAP

/-! 段落级试验。输入为已核实事实，参见 README 的适用域。 -/
namespace Pilot100

-- ASC 606-10-25-1 · 合同成立的五项条件
-- 范围内的客户合同须经批准且承诺履行，权利和付款条件可识别，有商业实质，且很可能收回几乎全部应得对价。收款判断由外部给出。
def contractGate (approved committed rights terms substance probable : Bool) : Bool :=
  approved && committed && rights && terms && substance && probable
example : contractGate true true true true true true = true := by decide
example : contractGate true true true true true false = false := by decide
example : contractGate true false true true true true = false := by decide

-- ASC 606-10-25-2 · 协议的可执行性
-- 给定协议及已核实的法律结论，至少两方并产生可执行权利和义务。书面形式并非必要条件。
def enforceableAgreement (parties : Nat) (rights obligations : Bool) : Bool :=
  decide (parties ≥ 2) && rights && obligations
example : enforceableAgreement 2 true true = true := by decide
example : enforceableAgreement 1 true true = false := by decide
example : enforceableAgreement 2 false true = false := by decide

-- ASC 606-10-25-3 · 合同期间
-- 把已查明的现时可执行期间表示为连续的首末期间，判断报告期是否落在其中。未模拟可收回性子句。
def inContractPeriod (first last current : Nat) : Bool :=
  decide (first ≤ current ∧ current ≤ last)
example : inContractPeriod 1 12 12 = true := by decide
example : inContractPeriod 1 12 13 = false := by decide

-- ASC 606-10-25-4 · 双方可无偿终止
-- 各方均有可执行的单方无偿终止权，尚无转移、收款或收款权时，触发无合同排除条款。
def excludedUnperformed (allMayExit transferred received entitled : Bool) : Bool :=
  allMayExit && !transferred && !received && !entitled
example : excludedUnperformed true false false false = true := by decide
example : excludedUnperformed true false false true = false := by decide
example : excludedUnperformed false false false false = false := by decide

-- ASC 606-10-25-5 · 已合格合同的重评限制
-- 初始满足条件且没有重大变化迹象时，禁止重新评估成立条件。结果只表示禁止是否生效。
def noReassessment (passedInitially significantSignal : Bool) : Bool :=
  passedInitially && !significantSignal
example : noReassessment true false = true := by decide
example : noReassessment true true = false := by decide

-- ASC 606-10-25-6 · 未合格合同的持续评估
-- 合同仍在评估范围内且原先未通过时，只要尚未满足条件就继续评估。
def keepAssessing (failedPreviously qualifiesNow : Bool) : Bool :=
  failedPreviously && !qualifiesNow
example : keepAssessing true false = true := by decide
example : keepAssessing true true = false := by decide

-- ASC 606-10-25-7 · 未合格合同的收款转收入
-- 仅限未通过成立条件且已经收款。不可退还，另须满足无剩余转移义务且已收几乎全部款项、合同终止、或对应标的已转移控制且已停止转移并无进一步转移义务之一。
def failedContractRevenue (nonrefundable noMore nearlyAll terminated control stopped : Bool) : Bool :=
  nonrefundable && ((noMore && nearlyAll) || terminated || (control && stopped && noMore))
example : failedContractRevenue true true true false false false = true := by decide
example : failedContractRevenue true false false true false false = true := by decide
example : failedContractRevenue true true false false true true = true := by decide
example : failedContractRevenue false true true true true true = false := by decide
example : failedContractRevenue true false false false true true = false := by decide

-- ASC 606-10-25-8 · 未合格时收到的对价
-- 未触发上一段且仍不合格时以收款额列负债。none 表示转交其他规则，不能直接推断已赚取收入。
def pendingLiability (received : Nat) (qualified exceptionMet : Bool) : Option Nat :=
  if qualified || exceptionMet then none else some received
example : pendingLiability 120 false false = some 120 := by decide
example : pendingLiability 120 false true = none := by decide
example : pendingLiability 120 true false = none := by decide

-- ASC 606-10-25-9 · 合同合并
-- 沿用 R01。相近时间、同一或关联客户，加上共同商业目标、价格联动或单一履约义务之一。
def combineContracts (near related package linked single : Bool) : Bool :=
  USGAAP.combine near related package linked single
example : combineContracts true true false true false = true := by decide
example : combineContracts false true false true false = false := by decide

-- ASC 606-10-25-10 · 合同变更成立
-- 经批准并改变可执行权利义务的范围或价格变动才作为变更。
def modification (approved changesRights scope price : Bool) : Bool :=
  approved && changesRights && (scope || price)
example : modification true true true false = true := by decide
example : modification false true true false = false := by decide
example : modification true true false false = false := by decide

-- ASC 606-10-25-11 · 变更价格待定
-- 范围变更已获批准但对应价格未定，触发受可变对价约束的估计程序。
def estimateChange (scopeApproved priceAgreed : Bool) : Bool :=
  scopeApproved && !priceAgreed
example : estimateChange true false = true := by decide
example : estimateChange true true = false := by decide

-- ASC 606-10-25-12 · 变更单独成约
-- 新增可区分标的且价格增幅反映适当调整后的单独售价。限已批准变更。
def separateChange (added distinctGoods priceReflectsSSP : Bool) : Bool :=
  added && distinctGoods && priceReflectsSSP
example : separateChange true true true = true := by decide
example : separateChange true true false = false := by decide
example : separateChange true false true = false := by decide

-- ASC 606-10-25-13 · 变更后剩余对价
-- 仅处理非单独成约且剩余标的可区分的 a 项。尚未确认的原估计加变更对价，其他路径返回 none。
def prospectivePool (separate remainingDistinct : Bool) (unrecognized change : Int) : Option Int :=
  if !separate && remainingDistinct then some (unrecognized + change) else none
example : prospectivePool false true 90 (-10) = some 80 := by decide
example : prospectivePool false false 90 10 = none := by decide
example : prospectivePool true true 90 10 = none := by decide

-- ASC 606-10-25-14 · 识别履约义务
-- 在单项或组合以及系列两类候选层级判定。系列内各项须可区分、实质相同且转移模式相同。
def obligationUnit (distinctUnit seriesDistinct similar samePattern : Bool) : Bool :=
  distinctUnit || (seriesDistinct && similar && samePattern)
example : obligationUnit true false false false = true := by decide
example : obligationUnit false true true true = true := by decide
example : obligationUnit false true true false = false := by decide

-- ASC 606-10-25-15 · 系列转移模式
-- 系列内每项都符合时段法且采用相同的进度衡量方法。
def seriesPattern (eachOverTime sameMethod : Bool) : Bool :=
  eachOverTime && sameMethod
example : seriesPattern true true = true := by decide
example : seriesPattern true false = false := by decide

-- ASC 606-10-25-16 · 明示和默示承诺
-- 明示承诺或惯例、政策、声明在订约时形成合理预期。只识别承诺，尚未划分履约义务。
def promised (express practice policy statement expectation : Bool) : Bool :=
  express || ((practice || policy || statement) && expectation)
example : promised false true false false true = true := by decide
example : promised false true false false false = false := by decide
example : promised true false false false false = true := by decide

-- ASC 606-10-25-16A · 不重大项目的成本
-- 以合同为尺度，相关履约义务收入先于不重大项目转移确认时预提其成本。限可适用本项的情形。
def minorAccrual (immaterial revenueFirst : Bool) (cost : Nat) : Nat :=
  if immaterial && revenueFirst then cost else 0
example : minorAccrual true true 30 = 30 := by decide
example : minorAccrual true false 30 = 0 := by decide

-- ASC 606-10-25-16B · 重大权利例外
-- 有重大权利的客户购买选择权排除在不重大项目的简化评估之外。
def blockedRelief (purchaseOption materialRight : Bool) : Bool :=
  purchaseOption && materialRight
example : blockedRelief true true = true := by decide
example : blockedRelief true false = false := by decide

-- ASC 606-10-25-17 · 履约准备活动
-- 必须执行的活动若没有向客户转移商品或服务，则从承诺项目中排除。
def excludeSetup (required transfers : Bool) : Bool :=
  required && !transfers
example : excludeSetup true false = true := by decide
example : excludeSetup true true = false := by decide

-- ASC 606-10-25-18 · 承诺类型举例
-- 只识别 e、f、j 项例示的待命服务、安排他人转让服务和附重大权利的购买选择权。未命中仍可能有其他承诺。
def listedPromise (standby arranging optionOffered materialRight : Bool) : Bool :=
  standby || arranging || (optionOffered && materialRight)
example : listedPromise false false true true = true := by decide
example : listedPromise false false true false = false := by decide
example : listedPromise true false false false = true := by decide

-- ASC 606-10-25-18A · 控制转移前运输
-- 与承诺商品相关的运输装卸若在控制转移前完成，按履约活动处理。
def preControlFulfillment (shipping beforeControl : Bool) : Bool :=
  shipping && beforeControl
example : preControlFulfillment true true = true := by decide
example : preControlFulfillment true false = false := by decide

-- ASC 606-10-25-18B · 控制转移后运输
-- 已一致选择履约活动政策时，商品收入先于后续运输确认则计提运费。未核查政策披露。
def shippingAccrual (afterControl elected revenueFirst : Bool) (cost : Nat) : Nat :=
  if afterControl && elected && revenueFirst then cost else 0
example : shippingAccrual true true true 8 = 8 := by decide
example : shippingAccrual true false true 8 = 0 := by decide
example : shippingAccrual true true false 8 = 0 := by decide

-- ASC 606-10-25-19 · 可区分的商品或服务
-- 沿用 R02。可独自获益或与可用资源共同获益，且合同中的承诺可单独识别。
def distinctItem (alone withResources separate : Bool) : Bool :=
  USGAAP.distinct alone withResources separate
example : distinctItem false true true = true := by decide
example : distinctItem true true false = false := by decide

-- ASC 606-10-25-20 · 可随时取得的资源
-- 只判断配套资源是否符合列举情形。可从本企业或其他企业单独购买，或客户已经取得。
def availableResource (soldHere soldElsewhere alreadyHeld : Bool) : Bool :=
  soldHere || soldElsewhere || alreadyHeld
example : availableResource false true false = true := by decide
example : availableResource false false false = false := by decide

-- ASC 606-10-25-21 · 不可单独识别的迹象
-- 重大整合、重大定制或高度相互依赖中任一项均提示进一步判断。只标记迹象。
def integrationSignal (integrated customized interdependent : Bool) : Bool :=
  integrated || customized || interdependent
example : integrationSignal false true false = true := by decide
example : integrationSignal false false false = false := by decide

-- ASC 606-10-25-22 · 组合至可区分
-- 按预先给定的逐步组合顺序，返回首个可区分层级的下标，从零开始。没有可区分组合时返回 none。
def firstDistinctBundle (layers : List Bool) : Option Nat :=
  layers.findIdx? (fun x => x)
example : firstDistinctBundle [false, false, true, true] = some 2 := by decide
example : firstDistinctBundle [false, false] = none := by decide
example : firstDistinctBundle [true] = some 0 := by decide

-- ASC 606-10-25-23 · 控制权转移与确认
-- 拆自 R04。限单项一次交付且金额已分配的情形，控制权转移后确认对应收入。
def transferredRevenue (controlPassed : Bool) (allocated : Nat) : Nat :=
  if controlPassed then allocated else 0
example : transferredRevenue true 120 = 120 := by decide
example : transferredRevenue false 120 = 0 := by decide

-- ASC 606-10-25-24 · 履约时间分类
-- 拆自 R04。在合同开始时判定，时段法不成立则适用时点法，未知则保留未知。some true 表示时点法。
def pointBasis (overTimeResult : Option Bool) : Option Bool :=
  overTimeResult.map Bool.not
example : pointBasis (some true) = some false := by decide
example : pointBasis (some false) = some true := by decide
example : pointBasis none = none := by decide

-- ASC 606-10-25-25 · 控制的两项能力
-- 客户能主导使用且能获得几乎所有剩余利益。阻止他人使用等相关证据纳入这两个外部判断。
def controlAbilities (directUse getBenefits : Bool) : Bool :=
  directUse && getBenefits
example : controlAbilities true true = true := by decide
example : controlAbilities true false = false := by decide

-- ASC 606-10-25-26 · 回购安排复核
-- 存在回购安排却未在控制权分析中考虑时标记遗漏。结果不决定资产是否转移。
def missingBuybackReview (agreement reviewed : Bool) : Bool :=
  agreement && !reviewed
example : missingBuybackReview true false = true := by decide
example : missingBuybackReview true true = false := by decide

-- ASC 606-10-25-27 · 时段法三条路径
-- 沿用 R03。同步取得并消耗利益、客户控制在建资产，或无替代用途且有迄今履约收款权。
def overTimeGate (consumes controlsWIP noAlternative rightToDate : Bool) : Bool :=
  USGAAP.overTime consumes controlsWIP noAlternative rightToDate
example : overTimeGate false false true true = true := by decide
example : overTimeGate false false true false = false := by decide
example : overTimeGate true false false false = true := by decide

-- ASC 606-10-25-28 · 无替代用途
-- 初始判断，或经批准且实质改变履约义务后的重新判断。给定实质性合同限制或实际限制。
def noAlternativeUse (contractRestriction practicalLimit : Bool) : Bool :=
  contractRestriction || practicalLimit
example : noAlternativeUse true false = true := by decide
example : noAlternativeUse false false = false := by decide

-- ASC 606-10-25-29 · 迄今履约收款权
-- 限非企业违约导致的终止。须有可执行权利，且整个期间都至少补偿已完成的履约。
def paymentRight (enforceable adequateThroughout : Bool) : Bool :=
  enforceable && adequateThroughout
example : paymentRight true true = true := by decide
example : paymentRight true false = false := by decide

-- ASC 606-10-25-30 · 时点确认门槛
-- 沿用 R04。排除时段法后，要求客户取得控制。控制为综合证据的结论，不能仅凭开票推断。
def pointTransfer (overTime controlPassed : Bool) : Bool :=
  USGAAP.pointOK overTime controlPassed
example : pointTransfer false true = true := by decide
example : pointTransfer true true = false := by decide
example : pointTransfer false false = false := by decide

-- ASC 606-10-25-31 · 时段法累计收入
-- 进度可靠且能反映履约，金额固定。返回分子和正分母，非法进度返回 none。
def progressRevenue (amount done total : Nat) : Option (Nat × Nat) :=
  if total = 0 ∨ done > total then none else some (amount * done, total)
example : progressRevenue 100 1 3 = some (100, 3) := by decide
example : progressRevenue 100 0 0 = none := by decide
example : progressRevenue 100 4 3 = none := by decide

-- ASC 606-10-25-32 · 进度方法的一致性
-- 时段法期末检查，一项义务只用一种方法，类似义务和环境保持一致，且期末重新计量。
def progressPolicy (methods : Nat) (consistent remeasured : Bool) : Bool :=
  decide (methods = 1) && consistent && remeasured
example : progressPolicy 1 true true = true := by decide
example : progressPolicy 2 true true = false := by decide
example : progressPolicy 1 true false = false := by decide

-- ASC 606-10-25-33 · 进度方法评估
-- 选择投入法或产出法时，未考虑所承诺商品或服务的性质即标记复核。
def methodReviewGap (inputOrOutput natureConsidered : Bool) : Bool :=
  inputOrOutput && !natureConsidered
example : methodReviewGap true false = true := by decide
example : methodReviewGap true true = false := by decide

-- ASC 606-10-25-34 · 排除未转移项目
-- 限进度可按单位相加的情形，只累计控制已转移的工作量。每项为控制状态与单位数。
def controlledUnits (items : List (Bool × Nat)) : Nat :=
  items.foldl (fun n it => if it.1 then n + it.2 else n) 0
example : controlledUnits [(true, 2), (false, 5)] = 2 := by decide
example : controlledUnits [(false, 2)] = 0 := by decide

-- ASC 606-10-25-35 · 履约进度估计变更
-- 情形导致履约结果变化时，检查是否更新计量并按估计变更处理。true 表示有遗漏。
def estimateGap (outcomeChanged updated asEstimate : Bool) : Bool :=
  outcomeChanged && !(updated && asEstimate)
example : estimateGap true true false = true := by decide
example : estimateGap true true true = false := by decide
example : estimateGap false false false = false := by decide

-- ASC 606-10-25-36 · 进度信息可靠性
-- 缺少必要可靠信息或无法合理计量时，停止按通常进度确认并检查下一段的成本路径。
def blockProgressMethod (reliable reasonable : Bool) : Bool :=
  !reliable || !reasonable
example : blockProgressMethod false false = true := by decide
example : blockProgressMethod true true = false := by decide
example : blockProgressMethod true false = true := by decide

-- ASC 606-10-25-37 · 按可收回成本确认
-- 时段义务的结果暂不能合理计量但预计能收回已发生成本时，以累计成本为收入。其他情形转交判断。
def costBasisRevenue (measurable recoverable : Bool) (incurred : Nat) : Option Nat :=
  if !measurable && recoverable then some incurred else none
example : costBasisRevenue false true 70 = some 70 := by decide
example : costBasisRevenue true true 70 = none := by decide
example : costBasisRevenue false false 70 = none := by decide

-- ASC 606-10-32-1 · 履约时确认的金额
-- 限单一已分配部分且一次履行。固定额加候选可变额，扣除其中受限制部分。受限额超出候选额时拒绝输入。
def allocatedRevenue (satisfied : Bool) (fixed variablePart constrained : Nat) : Option Nat :=
  if constrained > variablePart then none else some (if satisfied then fixed + variablePart - constrained else 0)
example : allocatedRevenue true 100 20 8 = some 112 := by decide
example : allocatedRevenue false 100 20 8 = some 0 := by decide
example : allocatedRevenue true 100 20 21 = none := by decide

-- ASC 606-10-32-2 · 剔除代收款
-- 限其余因素已调整，预计含代收款的总额减去第三方款项。防止自然数下溢。
def netPrice (gross forOthers : Nat) : Option Nat :=
  if forOthers ≤ gross then some (gross - forOthers) else none
example : netPrice 108 8 = some 100 := by decide
example : netPrice 100 101 = none := by decide

-- ASC 606-10-32-2A · 交易税政策选择
-- 选择统一排除政策时，政府针对特定创收交易同步征收且向客户收取的税才命中。排除总收入税和采购环节税。
def taxElection (elected government concurrentSpecific collected grossReceipts procurement : Bool) : Bool :=
  elected && government && concurrentSpecific && collected && !grossReceipts && !procurement
example : taxElection true true true true false false = true := by decide
example : taxElection true true true true true false = false := by decide
example : taxElection false true true true false false = false := by decide

-- ASC 606-10-32-4 · 交易价格的合同假设
-- 检查估计是否以按约转移且不假设取消、续约或变更为基础。
def pricePremise (performs cancelled renewed modified : Bool) : Bool :=
  performs && !cancelled && !renewed && !modified
example : pricePremise true false false false = true := by decide
example : pricePremise true false true false = false := by decide

-- ASC 606-10-32-7 · 隐含价格让步
-- 客户有根据的降价预期或证据显示企业订约时即有让步意图，均提示可变对价。另含明示变动。
def variableSignal (explicitTerm expectation intent : Bool) : Bool :=
  explicitTerm || expectation || intent
example : variableSignal false true false = true := by decide
example : variableSignal false false true = true := by decide
example : variableSignal false false false = false := by decide

-- ASC 606-10-32-8 · 期望值法
-- 仅在期望值预测更合适时使用。二结果情形，p 为第一结果的整数百分比。返回加权金额乘以 100，避免舍入。
def expectedHundredths (a b : Int) (p : Nat) : Option Int :=
  if p > 100 then none else some (a * (p : Int) + b * (100 - (p : Int)))
example : expectedHundredths 100 40 25 = some 5500 := by decide
example : expectedHundredths 100 40 100 = some 10000 := by decide
example : expectedHundredths 100 40 101 = none := by decide

-- ASC 606-10-32-10 · 退款负债
-- 已收全款，按当期预计无权收取部分计量。未涉及退货资产。
def refundDue (received entitled : Nat) : Option Nat :=
  if entitled ≤ received then some (received - entitled) else none
example : refundDue 100 90 = some 10 := by decide
example : refundDue 100 100 = some 0 := by decide
example : refundDue 100 101 = none := by decide

-- ASC 606-10-32-11 · 限制可变对价
-- 对非负估计，外部确定很可能不会出现重大累计收入转回的最高可纳入金额。仅执行金额上限。
def constrainedAmount (estimate supportedCap : Nat) : Nat :=
  min estimate supportedCap
example : constrainedAmount 80 50 = 50 := by decide
example : constrainedAmount 40 50 = 40 := by decide

-- ASC 606-10-32-14 · 期末交易价格重估
-- 涉及受限评估的合同，检查期末是否同时更新交易价格估计和可变对价的约束判断。true 表示遗漏。
def priceUpdateGap (periodEnd priceUpdated constraintUpdated : Bool) : Bool :=
  periodEnd && !(priceUpdated && constraintUpdated)
example : priceUpdateGap true true false = true := by decide
example : priceUpdateGap true true true = false := by decide
example : priceUpdateGap false false false = false := by decide

-- ASC 606-10-32-17 · 重大融资成分排除
-- 预付且客户决定时点，或重大变动取决于双方均不能实质控制的事件，或差价源自非融资且相称。
def financingExcluded (prepaid buyerTiming majorVariable outsideControl nonfinance proportionate : Bool) : Bool :=
  (prepaid && buyerTiming) || (majorVariable && outsideControl) || (nonfinance && proportionate)
example : financingExcluded true true false false false false = true := by decide
example : financingExcluded false false true true false false = true := by decide
example : financingExcluded false false false false true true = true := by decide
example : financingExcluded true false true false true false = false := by decide

-- ASC 606-10-32-18 · 一年内融资简化
-- 合同开始时预计付款与转移相隔的完整月数，至多 12 个月且选择简化时可省略调整。零月表示同期。
def skipFinancing (elected : Bool) (gapMonths : Nat) : Bool :=
  elected && decide (gapMonths ≤ 12)
example : skipFinancing true 12 = true := by decide
example : skipFinancing true 13 = false := by decide
example : skipFinancing false 12 = false := by decide

-- ASC 606-10-32-19 · 折现率锁定
-- 原合同不变，既定独立融资利率与本期采用利率按基点比较，识别擅自更新。未检查签约利率的估值。
def rateDrift (initialBps appliedBps : Int) : Bool :=
  initialBps != appliedBps
example : rateDrift 500 520 = true := by decide
example : rateDrift 500 500 = false := by decide

-- ASC 606-10-32-20 · 融资影响的列报
-- 就非零融资利息检查是否单列，且已有相关合同资产、应收款或合同负债。未判断可计入金额。
def interestGap (interest : Int) (separate asset receivable liability : Bool) : Bool :=
  interest != 0 && (!separate || !(asset || receivable || liability))
example : interestGap 8 false true false false = true := by decide
example : interestGap 8 true false false false = true := by decide
example : interestGap (-8) true false false true = false := by decide

-- ASC 606-10-32-21 · 非现金对价计量日
-- 有合理公允价值估计时，计量日取首次满足合同条件之日。用同一时间轴上的日序号表示。
def noncashDateOK (qualifiedOn measuredOn : Nat) : Bool :=
  qualifiedOn == measuredOn
example : noncashDateOK 3 3 = true := by decide
example : noncashDateOK 3 4 = false := by decide

-- ASC 606-10-32-22 · 无法估计非现金公允价值
-- 公允价值估计缺失表示不能合理估计，改用交换标的单独售价。有效的零估值保留。
def noncashBasis (fair : Option Nat) (sellingPrice : Nat) : Nat :=
  fair.getD sellingPrice
example : noncashBasis none 95 = 95 := by decide
example : noncashBasis (some 0) 95 = 0 := by decide
example : noncashBasis (some 70) 95 = 70 := by decide

-- ASC 606-10-32-23 · 非现金对价变动
-- 变动已拆分。交给可变对价规则的只是扣除形式本身所致变动后的余额，非直接入账额。
def nonformChange (totalDelta formDelta : Int) : Int :=
  totalDelta - formDelta
example : nonformChange 20 20 = 0 := by decide
example : nonformChange 5 12 = -7 := by decide

-- ASC 606-10-32-24 · 客户提供的投入
-- 客户为协助履约提供的商品或服务，企业取得控制后才作为非现金对价。
def contributedInput (facilitates controlled : Bool) : Bool :=
  facilitates && controlled
example : contributedInput true true = true := by decide
example : contributedInput true false = false := by decide

-- ASC 606-10-32-25 · 应付客户的对价
-- 已计量的客户付款没有换取可区分标的时全额冲减交易价格。换取可区分标的则转下一段。
def customerReduction (amount : Nat) (distinctExchange : Bool) : Option Nat :=
  if distinctExchange then none else some amount
example : customerReduction 40 false = some 40 := by decide
example : customerReduction 40 true = none := by decide

-- ASC 606-10-32-26 · 超过取得标的公允价值
-- 已换取可区分标的。超出公允价值部分冲减价格，无法合理估值时全额冲减。Nat 减法下限为零。
def excessPaid (payment : Nat) (fair : Option Nat) : Nat :=
  payment - fair.getD 0
example : excessPaid 120 (some 80) = 40 := by decide
example : excessPaid 80 (some 120) = 0 := by decide
example : excessPaid 120 none = 120 := by decide

-- ASC 606-10-32-27 · 冲减收入的时点
-- 一次性相关收入已知，取确认收入与支付或承诺支付两事件中较晚的时点，第二个参数已取支付和承诺中较早者。
def reductionDate (revenueDate paidOrPromised : Nat) : Nat :=
  max revenueDate paidOrPromised
example : reductionDate 3 9 = 9 := by decide
example : reductionDate 9 3 = 9 := by decide

-- ASC 606-10-32-30 · 单项系列的例外
-- 合同只有一项履约义务，且为系列并含可变对价时，提示复核系列内部的分配。
def seriesReview (obligations : Nat) (isSeries variablePrice : Bool) : Bool :=
  decide (obligations = 1) && isSeries && variablePrice
example : seriesReview 1 true true = true := by decide
example : seriesReview 1 true false = false := by decide
example : seriesReview 2 true true = false := by decide

-- ASC 606-10-32-31 · 相对单独售价分摊
-- 仅两项履约义务，按初始售价比例分给第一项，返回未约分的分子、分母。排除定向折扣与特定可变对价。
def relativeShare (price a b : Nat) : Option (Nat × Nat) :=
  if a + b = 0 then none else some (price * a, a + b)
example : relativeShare 120 2 1 = some (240, 3) := by decide
example : relativeShare 120 0 0 = none := by decide

-- ASC 606-10-32-33 · 估计单独售价的复核
-- 无直接可观察售价时，检查是否考虑可得信息、最大化可观察输入、保持一致且达到分配目标。true 表示有遗漏。
def sspGap (observable considered maximized consistent objective : Bool) : Bool :=
  !observable && !(considered && maximized && consistent && objective)
example : sspGap false true false true true = true := by decide
example : sspGap false true true true true = false := by decide

-- ASC 606-10-32-34 · 余值法资格
-- 售价高度分散而无代表性，或尚未定价且从未单售，才通过余值法的必要门槛。
def residualEligible (highlyVariable noPrice neverSoldAlone : Bool) : Bool :=
  highlyVariable || (noPrice && neverSoldAlone)
example : residualEligible false true true = true := by decide
example : residualEligible false true false = false := by decide
example : residualEligible true false false = true := by decide

-- ASC 606-10-32-36 · 合同折扣
-- 各项单独售价之和超过承诺对价的差额为折扣。只识别金额，分配须另查例外。
def bundleDiscount (prices : List Nat) (promisedTotal : Nat) : Nat :=
  prices.sum - promisedTotal
example : bundleDiscount [60, 40] 90 = 10 := by decide
example : bundleDiscount [60, 40] 105 = 0 := by decide

-- ASC 606-10-32-37 · 折扣定向分配
-- 须同时有经常单售、经常组合折售、折扣实质相同及归属可观察证据。
def targetDiscount (regularSingle regularBundle sameDiscount attributable : Bool) : Bool :=
  regularSingle && regularBundle && sameDiscount && attributable
example : targetDiscount true true true true = true := by decide
example : targetDiscount true true true false = false := by decide

-- ASC 606-10-32-40 · 可变对价定向分配
-- 条款具体关联某项履约努力或结果，且全额分配符合整体分配目标。
def targetVariable (specific consistentWithObjective : Bool) : Bool :=
  specific && consistentWithObjective
example : targetVariable true true = true := by decide
example : targetVariable true false = false := by decide

-- ASC 606-10-32-43 · 交易价格变动的当期影响
-- 按原分配基础算出分配额变动后，已全部履约则当期确认正负变动，完全未履约则当期不确认。排除部分履约。
def satisfiedDelta (fulfilled : Bool) (allocatedChange : Int) : Int :=
  if fulfilled then allocatedChange else 0
example : satisfiedDelta true (-20) = -20 := by decide
example : satisfiedDelta false 20 = 0 := by decide
example : satisfiedDelta true 20 = 20 := by decide

-- ASC 606-10-32-44 · 价格变化定向分配的限制
-- 仅检查变动全额分给部分项目时是否违反第 40 段门槛。true 提示违反，未处理合同变更。
def targetingViolation (subsetOnly specific consistent : Bool) : Bool :=
  subsetOnly && !targetVariable specific consistent
example : targetingViolation true true false = true := by decide
example : targetingViolation true true true = false := by decide
example : targetingViolation false false false = false := by decide

-- ASC 606-10-45-1 · 无条件收款权单列
-- 已履约或客户已付款时，若未结清的无条件收款权混入合同资产或负债，则标记列报问题。
def presentationGap (eitherPerformed unconditionalOpen separate : Bool) : Bool :=
  eitherPerformed && unconditionalOpen && !separate
example : presentationGap true true false = true := by decide
example : presentationGap true true true = false := by decide

-- ASC 606-10-45-2 · 合同负债
-- 沿用 R06。单一全额交易在商品转移前已付款或无条件款项已到期，触发合同负债列报。
def advanceLiability (transferred paid unconditional due : Bool) : Bool :=
  USGAAP.liability transferred paid unconditional due
example : advanceLiability false true false false = true := by decide
example : advanceLiability false false true true = true := by decide
example : advanceLiability false false true false = false := by decide
example : advanceLiability true true true true = false := by decide

-- ASC 606-10-45-3 · 合同资产
-- 商品已转移且享有对价权，未付款且付款未到期，剔除应列为应收款的部分。单一全额交易，不涉减值。
def conditionalAsset (transferred hasRight paid due receivable : Bool) : Bool :=
  transferred && hasRight && !paid && !due && !receivable
example : conditionalAsset true true false false false = true := by decide
example : conditionalAsset true true false false true = false := by decide
example : conditionalAsset false true false false false = false := by decide

-- ASC 606-10-45-4 · 应收款
-- 有现时权利，距到期只剩时间流逝或已经到期，且尚未结清。仅判别列报类别。
def receivableRight (presentRight onlyTimeOrDue settled : Bool) : Bool :=
  presentRight && onlyTimeOrDue && !settled
example : receivableRight true true false = true := by decide
example : receivableRight true false false = false := by decide
example : receivableRight true true true = false := by decide

-- ASC 606-10-45-5 · 合同资产使用其他名称
-- 采用替代名称但读者无法与应收款区分时标记信息缺口。
def labelGap (alternative distinguishable : Bool) : Bool :=
  alternative && !distinguishable
example : labelGap true false = true := by decide
example : labelGap true true = false := by decide

-- ASC 606-10-55-18 · 按有权开票金额确认
-- 简化方法已选，且有权开票额与迄今履约为客户提供的价值直接对应。其余情况转交常规进度法。
def invoiceRevenue (elected matchesValue : Bool) (rightToBill : Nat) : Option Nat :=
  if elected && matchesValue then some rightToBill else none
example : invoiceRevenue true true 110 = some 110 := by decide
example : invoiceRevenue true false 110 = none := by decide
example : invoiceRevenue false true 110 = none := by decide

-- ASC 606-10-55-23 · 附退货权销售
-- 限商品已转移且已收全款，依次返回收入、退款负债、收回商品权资产。资产金额须按 55-27 另行计量。
def returnSale (gross entitled recovery : Nat) : Option (Nat × Nat × Nat) :=
  (refundDue gross entitled).map (fun r => (entitled, r, recovery))
example : returnSale 100 80 12 = some (80, 20, 12) := by decide
example : returnSale 100 101 0 = none := by decide

-- ASC 606-10-55-26 · 期末退款估计调整
-- 仅退款预期发生变化，负债增加时冲减收入，减少时增加收入。
def refundRevenueChange (oldRefund newRefund : Nat) : Int :=
  (oldRefund : Int) - (newRefund : Int)
example : refundRevenueChange 15 22 = -7 := by decide
example : refundRevenueChange 22 15 = 7 := by decide
example : refundRevenueChange 15 15 = 0 := by decide

-- ASC 606-10-55-27 · 收回商品权资产
-- 初始账面基础扣除预计收回成本和价值损失。超过原账面额的情形退出模型，未覆盖后续列报。
def recoveryAsset (carrying recoveryCost decline : Nat) : Option Nat :=
  if recoveryCost + decline ≤ carrying then some (carrying - recoveryCost - decline) else none
example : recoveryAsset 15 2 1 = some 12 := by decide
example : recoveryAsset 10 8 4 = none := by decide

-- ASC 606-10-55-28 · 等同商品交换
-- 品种、质量、状况和价格都相同时，交换不按退货处理。未满足时仍须判断。
def exchangeExclusion (sameType quality condition price : Bool) : Bool :=
  sameType && quality && condition && price
example : exchangeExclusion true true true true = true := by decide
example : exchangeExclusion true true true false = false := by decide

-- ASC 606-10-55-31 · 单独购买的保修
-- 已承诺保修且客户可单独购买，触发单独履约义务规则。不能单购时仍需检查其他条款。
def separateWarranty (promisedWarranty soldSeparately : Bool) : Bool :=
  promisedWarranty && soldSeparately
example : separateWarranty true true = true := by decide
example : separateWarranty true false = false := by decide

-- ASC 606-10-55-79 · 寄售交货
-- 交给第三方销售且已经判定为寄售时，阻断按本次交货确认收入。寄售认定另作判断。
def consignmentBlock (deliveredForResale consigned : Bool) : Bool :=
  deliveredForResale && consigned
example : consignmentBlock true true = true := by decide
example : consignmentBlock true false = false := by decide

-- ASC 606-10-55-83 · 售后代管附加门槛
-- 沿用 R05。实质理由、单独识别、可立即交付、企业不能使用也不能改交他人。仍需一般控制判断。
def holdGate (substantive identified ready canUse redirect : Bool) : Bool :=
  USGAAP.holdChecks substantive identified ready canUse redirect
example : holdGate true true true false false = true := by decide
example : holdGate true true true false true = false := by decide
example : holdGate true true false false false = false := by decide

-- ASC 606-10-55-84 · 代管服务的剩余义务
-- 售后代管已确认商品收入，检查是否评估剩余义务并对存在的义务分配对价。true 表示遗漏。
def custodyGap (recognized assessed remaining allocated : Bool) : Bool :=
  recognized && (!assessed || (remaining && !allocated))
example : custodyGap true true true false = true := by decide
example : custodyGap true true true true = false := by decide
example : custodyGap true false false false = true := by decide

-- ASC 606-10-55-87 · 无法客观核实验收条件
-- 存在验收条款且无法客观确认符合约定时，在客户验收前阻断控制转移结论。
def acceptanceBlock (clause objective accepted : Bool) : Bool :=
  clause && !objective && !accepted
example : acceptanceBlock true false false = true := by decide
example : acceptanceBlock true false true = false := by decide
example : acceptanceBlock true true false = false := by decide

-- ASC 606-10-55-88 · 试用期控制转移
-- 试用期满前无付款承诺，客户未接受且试用未到期时阻断控制转移。解除阻断后仍需一般判断。
def trialBlock (trial uncommitted accepted expired : Bool) : Bool :=
  trial && uncommitted && !accepted && !expired
example : trialBlock true true false false = true := by decide
example : trialBlock true true true false = false := by decide
example : trialBlock true true false true = false := by decide

-- ASC 340-40-25-1 · 取得成本资本化
-- 拆自 R07。已判定的增量取得成本预计可收回时，满足简化选择前的资本化条件。
def costAsset (incremental recoverable : Bool) : Bool :=
  incremental && recoverable
example : costAsset true true = true := by decide
example : costAsset false true = false := by decide
example : costAsset true false = false := by decide

-- ASC 340-40-25-2 · 增量取得成本
-- 拆自 R07。取得合同而发生且若未取得就不会发生，才属于增量。
def incrementalCost (toObtain withoutWin : Bool) : Bool :=
  toObtain && !withoutWin
example : incrementalCost true false = true := by decide
example : incrementalCost true true = false := by decide
example : incrementalCost false false = false := by decide

-- ASC 340-40-25-3 · 取得合同与否均发生的成本
-- 无论是否取得都发生，且未明确约定无论成败都可向客户收取，触发当期费用化。例外不自动资本化。
def unavoidableExpense (withoutWin chargeRegardless : Bool) : Bool :=
  withoutWin && !chargeRegardless
example : unavoidableExpense true false = true := by decide
example : unavoidableExpense true true = false := by decide
example : unavoidableExpense false false = false := by decide

-- ASC 340-40-25-4 · 取得成本的一年简化
-- 沿用 R08。原可确认资产且已选择简化，按原摊销期的正整月计。零月退回核实。
def expenseElection (eligible elected : Bool) (months : Nat) : Option Bool :=
  if months = 0 then none else some (eligible && USGAAP.expenseNow elected months)
example : expenseElection true true 12 = some true := by decide
example : expenseElection true true 13 = some false := by decide
example : expenseElection true false 12 = some false := by decide
example : expenseElection true true 0 = none := by decide

-- ASC 340-40-25-5 · 履约成本资本化门槛
-- 限不归其他专题且无强制费用化的项目。直接相关、形成或增强未来履约资源、预计可收回三者都要满足。
def fulfillGate (direct futureResource recoverable : Bool) : Bool :=
  direct && futureResource && recoverable
example : fulfillGate true true true = true := by decide
example : fulfillGate true false true = false := by decide

-- ASC 340-40-25-6 · 其他专题优先
-- 履约成本已归属于存货或其他专门规定时，转交相应专题。
def routeElsewhere (fulfillment inventory otherGuidance : Bool) : Bool :=
  fulfillment && (inventory || otherGuidance)
example : routeElsewhere true true false = true := by decide
example : routeElsewhere true false false = false := by decide
example : routeElsewhere true false true = true := by decide

-- ASC 340-40-25-7 · 直接相关成本类型
-- 限可识别合同。直接人工、材料、直接相关分摊、约定可收取或仅因签约发生任一项命中，仍需检查资本化条件。
def directCost (labor material allocation chargeable onlyBecause : Bool) : Bool :=
  labor || material || allocation || chargeable || onlyBecause
example : directCost false false true false false = true := by decide
example : directCost false false false false false = false := by decide

-- ASC 340-40-25-8 · 应立即费用化的履约成本
-- 未明定可收取的管理费、未计入定价的浪费、过去履约成本或无法区分过去与未来的成本。
def fulfillExpense (admin chargeable unpricedWaste past unclear : Bool) : Bool :=
  (admin && !chargeable) || unpricedWaste || past || unclear
example : fulfillExpense true false false false false = true := by decide
example : fulfillExpense true true false false false = false := by decide
example : fulfillExpense false false false false true = true := by decide

-- ASC 340-40-35-1 · 合同成本摊销
-- 沿用 R09。单一均匀转移服务且估计不变。返回累计摊销额的分子、分母，期满封顶，零期限退出。
def linearCost (cost months elapsed : Nat) : Option (Int × Nat) :=
  if months = 0 then none else some (USGAAP.amortNum cost months elapsed, months)
example : linearCost 120 12 3 = some (360, 12) := by decide
example : linearCost 120 12 15 = some (1440, 12) := by decide
example : linearCost 120 0 0 = none := by decide

-- ASC 340-40-35-2 · 摊销估计变更
-- 预计转移时间重大变化时，若未更新摊销或未按估计变更处理则标记。
def amortizationGap (timingShift updated estimateTreatment : Bool) : Bool :=
  timingShift && (!updated || !estimateTreatment)
example : amortizationGap true true false = true := by decide
example : amortizationGap true true true = false := by decide
example : amortizationGap false false false = false := by decide

-- ASC 340-40-35-3 · 合同成本减值
-- 剩余对价包括预计将收与已收未确认部分，均按 35-4 预处理。扣除未费用化相关直接成本，净额为负时退出，其他情况确认账面超额。
def contractLoss (book future unearned directCosts : Nat) : Option Nat :=
  if future + unearned < directCosts then none else some (book - (future + unearned - directCosts))
example : contractLoss 70 90 20 50 = some 10 := by decide
example : contractLoss 60 90 20 50 = some 0 := by decide
example : contractLoss 60 10 0 50 = none := by decide

-- ASC 340-40-35-5 · 减值测试顺序
-- 三层均适用时，先测其他相关资产，再测合同成本，最后将调整后的账面额纳入资产组或报告单位。参数是步骤序号。
def testingOrder (otherStep contractStep groupStep : Nat) (updatedIncluded : Bool) : Bool :=
  decide (otherStep < contractStep ∧ contractStep < groupStep) && updatedIncluded
example : testingOrder 1 2 3 true = true := by decide
example : testingOrder 2 1 3 true = false := by decide
example : testingOrder 1 2 3 false = false := by decide

-- ASC 340-40-35-6 · 已确认减值不得转回
-- 已确认的合同成本减值存在时，拟转回正金额触发违规标记。
def reversalViolation (priorLoss proposed : Nat) : Bool :=
  decide (0 < priorLoss ∧ 0 < proposed)
example : reversalViolation 5 1 = true := by decide
example : reversalViolation 5 0 = false := by decide

-- ASC 360-10-35-17 · 长期资产可收回性
-- 沿用 R10。持有使用且已触发测试的资产组。账面额同时超过未折现使用及处置净现金流和公允价值时，损失为账面额减公允价值。
def longLivedLoss (book flows fair : Int) : Int :=
  USGAAP.loss book flows fair
example : longLivedLoss 1000 999 700 = 300 := by decide
example : longLivedLoss 1000 1000 700 = 0 := by decide
example : longLivedLoss 1000 999 1001 = 0 := by decide

end Pilot100
