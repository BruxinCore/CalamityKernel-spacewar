#ifndef CALY_618_COMPAT_H
#define CALY_618_COMPAT_H
#ifndef del_timer
#define del_timer timer_delete
#endif
#ifndef del_timer_sync
#define del_timer_sync timer_delete_sync
#endif
#ifndef from_timer
#define from_timer(var, callback_timer, timer_fieldname) \
	timer_container_of(var, callback_timer, timer_fieldname)
#endif
#ifndef ida_simple_get
#define ida_simple_get(ida, start, end, gfp) \
	ida_alloc_range(ida, start, (end) ? (end) - 1 : INT_MAX, gfp)
#endif
#ifndef ida_simple_remove
#define ida_simple_remove(ida, id) ida_free(ida, id)
#endif
#ifndef nth_page
#define nth_page(page, n) ((page) + (n))
#endif
#ifndef SPI_CS_CNT_MAX
#define SPI_CS_CNT_MAX SPI_DEVICE_CS_CNT_MAX
#endif
#ifndef PIN_CONFIG_OUTPUT
#define PIN_CONFIG_OUTPUT PIN_CONFIG_LEVEL
#endif
#endif

#ifndef iommu_present
#define iommu_present(bus) (true)
#endif

#ifndef SND_SOC_DAIFMT_CBS_CFS
#define SND_SOC_DAIFMT_CBS_CFS SND_SOC_DAIFMT_CBC_CFC
#endif
#ifndef SND_SOC_DAIFMT_CBM_CFS
#define SND_SOC_DAIFMT_CBM_CFS SND_SOC_DAIFMT_CBP_CFC
#endif
#ifndef SND_SOC_DAIFMT_CBM_CFM
#define SND_SOC_DAIFMT_CBM_CFM SND_SOC_DAIFMT_CBP_CFP
#endif

#ifndef CLK_DONT_HOLD_STATE
#define CLK_DONT_HOLD_STATE 0
#endif
#ifndef QCOM_ICC_TAG_PERF_MODE
#define QCOM_ICC_TAG_PERF_MODE (1U << 3)
#endif
#ifndef irq_domain_add_tree
#define irq_domain_add_tree(of_node, ops, host_data) \
	irq_domain_create_tree(of_fwnode_handle((struct device_node *)(of_node)), ops, host_data)
#endif
#ifndef irq_domain_add_linear
#define irq_domain_add_linear(of_node, size, ops, host_data) \
	irq_domain_create_linear(of_fwnode_handle((struct device_node *)(of_node)), size, ops, host_data)
#endif

#ifndef of_node_to_fwnode
#define of_node_to_fwnode of_fwnode_handle
#endif
#ifndef zap_vma_ptes
#define zap_vma_ptes zap_special_vma_range
#endif

#ifndef in_irq
#define in_irq() in_hardirq()
#endif
#ifndef snd_soc_component_get_dapm
#define snd_soc_component_get_dapm(c) snd_soc_component_to_dapm(c)
#endif
#ifndef snd_soc_kcontrol_component
#define snd_soc_kcontrol_component(k) ((struct snd_soc_component *)snd_kcontrol_chip(k))
#endif

#ifndef snd_soc_dapm_kcontrol_widget
#define snd_soc_dapm_kcontrol_widget(k) snd_soc_dapm_kcontrol_to_widget(k)
#endif
#ifndef snd_soc_dapm_kcontrol_dapm
#define snd_soc_dapm_kcontrol_dapm(k) snd_soc_dapm_kcontrol_to_dapm(k)
#endif
#ifndef snd_soc_dapm_kcontrol_component
#define snd_soc_dapm_kcontrol_component(k) snd_soc_dapm_kcontrol_to_component(k)
#endif

#ifndef snd_soc_component_get_bias_level
#define snd_soc_component_get_bias_level(c) snd_soc_dapm_get_bias_level(snd_soc_component_to_dapm(c))
#endif
