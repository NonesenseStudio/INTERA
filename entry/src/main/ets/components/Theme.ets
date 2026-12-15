import { deviceInfo } from '@kit.BasicServicesKit'
import lazy { uiMaterial } from '@kit.ArkUI'

export class Theme {
  static readonly paper = '#F5F8FF'
  static readonly ink = '#172B4D'
  static readonly muted = '#4C6080'
  static readonly blue = '#305FB9'
  static readonly ice = '#70D9FF'
  static readonly violet = '#AC91FF'
  static readonly glass = '#BBFFFFFF'
  static readonly inset = 22
  static readonly motion = 380
  static readonly press: ClickEffect = { level: ClickEffectLevel.LIGHT, scale: 0.97 }
  static readonly sky: LinearGradientOptions = {
    angle: 158, colors: [['#FBFCFF', 0], ['#DCEFFF', 0.32], ['#EAE7FF', 0.63], [Theme.paper, 1]]
  }
}

export class LightButton implements AttributeModifier<ButtonAttribute> {
  applyNormalAttribute(button: ButtonAttribute): void {
    // 系统材质接管背景、描边和阴影，避免重复叠加。
    if (deviceInfo.sdkApiVersion >= 26) {
      try {
        if (uiMaterial.isImmersiveMaterialSupported() &&
          uiMaterial.getMaterialInfo().state !== uiMaterial.MaterialState.DISABLE) {
          button.systemMaterial(new uiMaterial.ImmersiveMaterial({
            style: uiMaterial.ImmersiveStyle.THIN,
            materialColor: '#52FFFFFF', colorInvert: false, applyShadow: true,
            interactive: true, lightEffect: { color: '#BDEFFF' }
          }))
          return
        }
      } catch {
        // 材质不可用时保持按钮可读和可点击。
      }
    }
    button.backgroundColor(Theme.glass).border({ width: 1, color: '#EFFFFFFF' })
      .shadow({ radius: 16, color: '#103055A0', offsetY: 5 }).clickEffect(Theme.press)
  }
}
