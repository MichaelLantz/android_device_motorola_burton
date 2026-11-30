#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from the burton device (core_64_bit_only + full_base_telephony live in device.mk)
$(call inherit-product, device/motorola/burton/device.mk)

# Inherit some common Lineage stuff
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_NAME := lineage_burton
PRODUCT_DEVICE := burton
PRODUCT_BRAND := motorola
PRODUCT_MODEL := motorola edge plus
PRODUCT_MANUFACTURER := motorola

PRODUCT_GMS_CLIENTID_BASE := android-motorola

# Fingerprint spoof carried over from the Neoteric tree (Android 12 stock, reteu)
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="burton_reteu-user 12 S1PB32.41-10-17-3-4 f9362b-54db3 release-keys" \
    BuildFingerprint=motorola/burton_reteu/burton:12/S1PB32.41-10-17-3-4/f9362b-54db3:user/release-keys \
    DeviceName=burton \
    DeviceProduct=burton_reteu \
    SystemDevice=burton \
    SystemName=burton_reteu
