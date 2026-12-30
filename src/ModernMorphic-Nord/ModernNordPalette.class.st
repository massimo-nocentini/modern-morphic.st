"
I hold the canonical 16-color Arctic Nord palette (`https://www.nordtheme.com/docs/colors-and-palettes`), organized into its four official sub-palettes:

- **Polar Night** (`nord0` `#2E3440`, `nord1` `#3B4252`, `nord2` `#434C5E`, `nord3` `#4C566A`);
- **Snow Storm** (`nord4` `#D8DEE9`, `nord5` `#E5E9F0`, `nord6` `#ECEFF4`);
- **Frost** (`nord7` `#8FBCBB`, `nord8` `#88C0D0`, `nord9` `#81A1C1`, `nord10` `#5E81AC`);
- **Aurora** (`nord11` `#BF616A`, `nord12` `#D08770`, `nord13` `#EBCB8B`, `nord14` `#A3BE8C`, `nord15` `#B48EAD`).

License: MIT (`LICENSE`).
"
Class {
	#name : 'ModernNordPalette',
	#superclass : 'Object',
	#classInstVars : [
		'colors'
	],
	#category : 'ModernMorphic-Nord',
	#package : 'ModernMorphic-Nord'
}

{ #category : 'accessing' }
ModernNordPalette class >> auroraNames [

	^ #( #nord11 #nord12 #nord13 #nord14 #nord15 )
]

{ #category : 'private' }
ModernNordPalette class >> buildColors [

	| dict |
	dict := IdentityDictionary new.
	#(
		#( #nord0 '2E3440' )
		#( #nord1 '3B4252' )
		#( #nord2 '434C5E' )
		#( #nord3 '4C566A' )
		#( #nord4 'D8DEE9' )
		#( #nord5 'E5E9F0' )
		#( #nord6 'ECEFF4' )
		#( #nord7 '8FBCBB' )
		#( #nord8 '88C0D0' )
		#( #nord9 '81A1C1' )
		#( #nord10 '5E81AC' )
		#( #nord11 'BF616A' )
		#( #nord12 'D08770' )
		#( #nord13 'EBCB8B' )
		#( #nord14 'A3BE8C' )
		#( #nord15 'B48EAD' )
	) do: [ :pair |
		dict at: pair first put: (Color fromHexString: pair second) ].
	^ dict
]

{ #category : 'accessing' }
ModernNordPalette class >> colorNamed: aSymbol [

	^ self colors
		  at: aSymbol
		  ifAbsent: [ KeyNotFound signalFor: aSymbol ]
]

{ #category : 'accessing' }
ModernNordPalette class >> colors [

	^ colors ifNil: [ colors := self buildColors ]
]

{ #category : 'accessing' }
ModernNordPalette class >> frostNames [

	^ #( #nord7 #nord8 #nord9 #nord10 )
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord0 [

	^ self colorNamed: #nord0
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord1 [

	^ self colorNamed: #nord1
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord10 [

	^ self colorNamed: #nord10
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord11 [

	^ self colorNamed: #nord11
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord12 [

	^ self colorNamed: #nord12
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord13 [

	^ self colorNamed: #nord13
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord14 [

	^ self colorNamed: #nord14
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord15 [

	^ self colorNamed: #nord15
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord2 [

	^ self colorNamed: #nord2
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord3 [

	^ self colorNamed: #nord3
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord4 [

	^ self colorNamed: #nord4
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord5 [

	^ self colorNamed: #nord5
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord6 [

	^ self colorNamed: #nord6
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord7 [

	^ self colorNamed: #nord7
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord8 [

	^ self colorNamed: #nord8
]

{ #category : 'accessing - colors' }
ModernNordPalette class >> nord9 [

	^ self colorNamed: #nord9
]

{ #category : 'accessing' }
ModernNordPalette class >> orderedColorNames [

	^ #( #nord0 #nord1 #nord2 #nord3 #nord4 #nord5 #nord6 #nord7 #nord8 #nord9 #nord10 #nord11 #nord12 #nord13 #nord14 #nord15 )
]

{ #category : 'accessing' }
ModernNordPalette class >> polarNightNames [

	^ #( #nord0 #nord1 #nord2 #nord3 )
]

{ #category : 'class initialization' }
ModernNordPalette class >> reset [

	colors := nil
]

{ #category : 'accessing' }
ModernNordPalette class >> snowStormNames [

	^ #( #nord4 #nord5 #nord6 )
]
