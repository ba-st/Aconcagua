Class {
	#name : 'AcUnitReference',
	#superclass : 'Object',
	#instVars : [
		'catalogName',
		'unitName'
	],
	#category : 'Aconcagua-Quantitative-Analysis',
	#package : 'Aconcagua-Quantitative-Analysis'
}

{ #category : 'catalogs' }
AcUnitReference class >> catalogs [
	"Each class-side <unitCatalog: #key> method answers a provider.
	The key persists across sessions. Providers implement units for resolution."
	| catalogs |
	catalogs := Dictionary new.
	(Pragma allNamed: #unitCatalog: in: self class) do: [ :declaration |
		| key |
		key := declaration arguments first.
		(catalogs includesKey: key) ifTrue: [
			self error: 'Duplicate unit catalog key: ', key ].
		catalogs at: key put: (self perform: declaration methodSelector) ].
	^ catalogs
]

{ #category : 'examples' }
AcUnitReference class >> exampleTablespoonName [
	<gtExample>
	| tablespoon tbspName |
	tablespoon := USCustomaryUnits units >> #tablespoon.
	tbspName := self of: tablespoon.
	tbspName should equal: (self in: #us named: #tablespoon).
	(tbspName resolve == tablespoon) should equal: true.
	^ tbspName
]

{ #category : 'examples' }
AcUnitReference class >> exampleTwoNamesForOneObject [
	<gtExample>
	| kitchen tablespoon |
	kitchen := Namespace new.
	tablespoon := USCustomaryUnits units >> #tablespoon.
	kitchen
		bind: #tablespoon to: tablespoon;
		bind: #tbsp to: tablespoon.
	(kitchen namesFor: tablespoon) asSet should equal: #(tablespoon tbsp) asSet.
	(kitchen namesFor: tablespoon copy) isEmpty should equal: true.
	^ kitchen
]

{ #category : 'instance creation' }
AcUnitReference class >> in: aCatalogName named: aUnitName [
	^ self new initializeIn: aCatalogName named: aUnitName
]

{ #category : 'catalogs' }
AcUnitReference class >> internationalSystemCatalog [
	<unitCatalog: #si>
	^ InternationalSystemOfUnits
]

{ #category : 'lookup' }
AcUnitReference class >> of: aUnit [
	^ self of: aUnit ifAbsent: [ self error: 'This unit has no catalog name' ]
]

{ #category : 'lookup' }
AcUnitReference class >> of: aUnit ifAbsent: aBlock [
	| result |
	self catalogs keysAndValuesDo: [ :catalog :provider |
		(provider units namesFor: aUnit) do: [ :aString |
			result ifNotNil: [ self error: 'More than one catalog name for this unit' ].
			result := self in: catalog named: aString ] ].
	^ result ifNil: aBlock
]

{ #category : 'catalogs' }
AcUnitReference class >> usCustomaryCatalog [
	<unitCatalog: #us>
	^ USCustomaryUnits
]

{ #category : 'comparing' }
AcUnitReference >> = another [
	^ self class == another class
		and: [ catalogName = another catalogName
		and: [ unitName = another unitName ] ]
]

{ #category : 'accessing' }
AcUnitReference >> catalogName [
	^ catalogName
]

{ #category : 'comparing' }
AcUnitReference >> hash [
	^ catalogName hash bitXor: unitName hash
]

{ #category : 'initialization' }
AcUnitReference >> initializeIn: aCatalogName named: aUnitName [
	catalogName := aCatalogName.
	unitName := aUnitName
]

{ #category : 'printing' }
AcUnitReference >> printOn: aStream [
	aStream
		nextPutAll: catalogName;
		nextPut: $/;
		nextPutAll: unitName
]

{ #category : 'lookup' }
AcUnitReference >> resolve [
	| provider |
	provider := self class catalogs at: catalogName.
	^ provider units >> unitName
]

{ #category : 'lookup' }
AcUnitReference >> resolveExpectingSymbol: aSymbol [
	| unit |
	unit := self resolve.
	unit symbol = aSymbol
		ifFalse: [ self error: 'The unit symbol has changed for ', unitName ].
	^ unit
]

{ #category : 'accessing' }
AcUnitReference >> unitName [
	^ unitName
]
