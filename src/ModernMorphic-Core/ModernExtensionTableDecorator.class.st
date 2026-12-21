"
I am a Calypso `ClyTableDecorator` active while any `ModernMorphic` theme is installed.

Together with `classExtensionColor` returning `textColor` across all `ModernMorphic` themes, I render extended classes, extension methods, and external-package extension protocol groups (`*PackageName`) in **italic** instead of purple. When `ModernMorphic` is uninstalled (`ModernMorphic isInstalled == false`), I become a no-op so stock Pharo styling is preserved untouched.
"
Class {
	#name : 'ModernExtensionTableDecorator',
	#superclass : 'ClyTableDecorator',
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'decoration' }
ModernExtensionTableDecorator class >> classDecorationStrategy [

	<classAnnotation>
	^ ClyTableDecorationStrategyAnnotation for: ClyClass asCalypsoItemContext
]

{ #category : 'decoration' }
ModernExtensionTableDecorator class >> decorateTableCell: anItemCellMorph of: aDataSourceItem [

	anItemCellMorph label clyAddEmphasis: TextEmphasis italic
]

{ #category : 'testing' }
ModernExtensionTableDecorator class >> isExtendedClassItem: aDataSourceItem inBrowser: aBrowser [

	| extendedTagClass definition |
	extendedTagClass := Smalltalk globals at: #ClyExtendedClassTag ifAbsent: [ nil ].
	(extendedTagClass notNil and: [ aDataSourceItem isMarkedWith: extendedTagClass ])
		ifTrue: [ ^ true ].
	(aBrowser notNil and: [ aBrowser respondsTo: #isPackagePartOfSelection: ])
		ifTrue: [
			definition := [ aDataSourceItem systemDefinition ]
				              on: Error
				              do: [ :e | nil ].
			(definition notNil and: [ definition respondsTo: #definingPackage ])
				ifTrue: [ ^ (aBrowser isPackagePartOfSelection: definition definingPackage) not ] ].
	^ false
]

{ #category : 'testing' }
ModernExtensionTableDecorator class >> isExtensionMethodItem: aDataSourceItem inBrowser: aBrowser [

	| obj definition |
	obj := aDataSourceItem actualObject.
	((obj respondsTo: #isExtension) and: [ obj isExtension ]) ifTrue: [ ^ true ].
	(aBrowser notNil and: [ aBrowser respondsTo: #isPackagePartOfSelection: ])
		ifTrue: [
			definition := [ aDataSourceItem systemDefinition ]
				              on: Error
				              do: [ :e | nil ].
			(definition notNil and: [ definition respondsTo: #definingPackage ])
				ifTrue: [ ^ (aBrowser isPackagePartOfSelection: definition definingPackage) not ] ].
	^ false
]

{ #category : 'decoration' }
ModernExtensionTableDecorator class >> methodDecorationStrategy [

	<classAnnotation>
	^ ClyTableDecorationStrategyAnnotation for: ClyMethod asCalypsoItemContext
]

{ #category : 'decoration' }
ModernExtensionTableDecorator class >> methodGroupDecorationStrategy [

	<classAnnotation>
	^ ClyTableDecorationStrategyAnnotation for: ClyMethodGroup asCalypsoItemContext
]

{ #category : 'decoration' }
ModernExtensionTableDecorator class >> priority [

	^ 50
]

{ #category : 'decoration' }
ModernExtensionTableDecorator class >> wantsDecorateTableCellInContext: itemContext [

	| item browser obj extGroupClass |
	ModernMorphic isInstalled ifFalse: [ ^ false ].
	(super wantsDecorateTableCellInContext: itemContext) ifFalse: [ ^ false ].
	item := itemContext lastSelectedItem.
	item ifNil: [ ^ false ].
	browser := itemContext browser.
	obj := item actualObject.
	extGroupClass := Smalltalk globals at: #ClyExternalPackageMethodGroup ifAbsent: [ nil ].
	(extGroupClass notNil and: [ obj isKindOf: extGroupClass ]) ifTrue: [ ^ true ].
	(obj isKindOf: CompiledMethod) ifTrue: [
		^ self isExtensionMethodItem: item inBrowser: browser ].
	^ self isExtendedClassItem: item inBrowser: browser
]
