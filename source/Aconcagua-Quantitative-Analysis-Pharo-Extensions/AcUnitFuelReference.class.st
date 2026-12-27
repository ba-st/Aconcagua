Class {
	#name : 'AcUnitFuelReference',
	#superclass : 'Object',
	#instVars : [
		'catalogName',
		'unitName',
		'unitSymbol'
	],
	#category : 'Aconcagua-Quantitative-Analysis-Pharo-Extensions',
	#package : 'Aconcagua-Quantitative-Analysis-Pharo-Extensions'
}

{ #category : 'examples' }
AcUnitFuelReference class >> exampleIngredientByQuantity [
	<gtExample>
	| index bytes restored |
	index := Dictionary new
		at: 3 * (USCustomaryUnits units >> #tablespoon) put: #honey;
		yourself.
	bytes := ByteArray new: 100 streamContents: [ :stream |
		FLSerializer new
			object: index;
			onStream: stream;
			serialize ].
	restored := FLMaterializer new
		onStream: bytes readStream;
		materializeRoot.
	(restored at: 9 * (USCustomaryUnits units >> #teaspoon)) should equal: #honey.
	^ restored
]

{ #category : 'examples' }
AcUnitFuelReference class >> exampleReopenedHoney [
	<gtExample>
	| tablespoon teaspoon honey bytes restored |
	tablespoon := USCustomaryUnits units >> #tablespoon.
	teaspoon := USCustomaryUnits units >> #teaspoon.
	honey := 3 * tablespoon.
	bytes := ByteArray new: 100 streamContents: [ :stream |
		FLSerializer new
			object: honey;
			onStream: stream;
			serialize ].
	restored := FLMaterializer new
		onStream: bytes readStream;
		materializeRoot.
	(restored unit == tablespoon) should equal: true.
	(restored convertTo: teaspoon) should equal: 9 * teaspoon.
	^ restored
]

{ #category : 'instance creation' }
AcUnitFuelReference class >> for: aUnit ifAbsent: aBlock [
	| reference |
	reference := AcUnitReference of: aUnit ifAbsent: [ ^ aBlock value ].
	^ self new
		catalog: reference catalogName
		name: reference unitName
		symbol: aUnit symbol
]

{ #category : 'fuel' }
AcUnitFuelReference class >> materializeFrom: aDecoder [
	| catalog key symbol |
	catalog := aDecoder nextEncodedString asSymbol.
	key := aDecoder nextEncodedString asByteArray utf8Decoded asSymbol.
	symbol := aDecoder nextEncodedString asByteArray utf8Decoded.
	^ (AcUnitReference in: catalog named: key) resolveExpectingSymbol: symbol
]

{ #category : 'initialization' }
AcUnitFuelReference >> catalog: aCatalogName name: aUnitName symbol: aSymbol [
	catalogName := aCatalogName.
	unitName := aUnitName.
	unitSymbol := aSymbol
]

{ #category : 'fuel' }
AcUnitFuelReference >> fuelAccept: aMapper [
	^ aMapper visitHookPrimitive: self
]

{ #category : 'fuel' }
AcUnitFuelReference >> serializeOn: anEncoder [
	anEncoder
		encodeString: catalogName asString;
		encodeString: unitName asString utf8Encoded asString;
		encodeString: unitSymbol utf8Encoded asString
]
