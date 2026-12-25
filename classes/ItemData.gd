extends Resource

# create custom classname
class_name ItemData

# abstract attributes
@export var name: StringName

# can just upload an image and still be recognized, images inherit from Texture2D
@export var icon: Texture2D
