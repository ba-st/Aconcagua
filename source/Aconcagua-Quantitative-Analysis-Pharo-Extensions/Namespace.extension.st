Extension { #name : 'Namespace' }

{ #category : '*Aconcagua-Quantitative-Analysis-Pharo-Extensions' }
Namespace >> namesFor: anObject [
	"Answer every name bound to this object, including aliases."
	^ self names select: [ :name | (self >> name) == anObject ]
]
