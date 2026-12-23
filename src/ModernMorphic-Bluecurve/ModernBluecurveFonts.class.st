"
I am the fonts of `ModernBluecurveTheme` (see `FontsFamilySet`): Luxi Sans, the font of the original Bluecurve, for the UI, and Noto Sans Mono for code, since Luxi Mono has no Greek letters, arrows or mathematical signs.

```smalltalk
ModernBluecurveFonts useAsDefault.
LuxiSansFonts useAsDefault.	""Luxi Mono for code too""
```

My faces are those of `LuxiSansFonts` and of `NotoSansFonts` (`fonts.st`, groups `Luxi` and `Noto`), unmodified and under their own licenses.
"
Class {
	#name : 'ModernBluecurveFonts',
	#superclass : 'FontsFamilySet',
	#category : 'ModernMorphic-Bluecurve',
	#package : 'ModernMorphic-Bluecurve'
}

{ #category : 'accessing' }
ModernBluecurveFonts class >> codeFamilyName [

	^ 'Noto Sans Mono'
]

{ #category : 'accessing' }
ModernBluecurveFonts class >> faces [

	^ {
		  LuxiSansRegular.
		  LuxiSansBold.
		  LuxiSansOblique.
		  LuxiSansBoldOblique.
		  NotoSansMonoRegular.
		  NotoSansMonoBold.
		  NotoSansMonoItalic.
		  NotoSansMonoBoldItalic }
]

{ #category : 'accessing' }
ModernBluecurveFonts class >> license [

	^ 'Bigelow & Holmes Inc. and URW++ GmbH license (Luxi Sans; see COPYRIGHT-Luxi.txt) and SIL Open Font License 1.1 (Noto Sans Mono)'
]

{ #category : 'accessing' }
ModernBluecurveFonts class >> uiFamilyName [

	^ 'Luxi Sans'
]
