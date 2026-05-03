using Godot;
using System;

public partial class Mob : CharacterBody2D
{
	// Called when the node enters the scene tree for the first time.
	private CharacterBody2D Player;
	private AnimatedSprite2D _animatedSprite2D;
	private float speed = 20f;
	public override void _Ready()
	{
		Player = GetNode<CharacterBody2D>("/root/Game/Player2/CharacterBody2D");
		_animatedSprite2D = GetNode<AnimatedSprite2D>("AnimatedSprite2D");
	}

	// Called every frame. 'delta' is the elapsed time since the previous frame.
	public override void _Process(double delta)
	{
		// direction from mob to player
		var direction = GlobalPosition.DirectionTo(Player.GlobalPosition);
		
		// flipping animation to make the mob look at player
		if(Mathf.Abs(direction.Angle()) >= Mathf.Pi/2){
			if(!_animatedSprite2D.FlipH){
				_animatedSprite2D.FlipH = true;
			}
		}
		else{
			if(_animatedSprite2D.FlipH){
				_animatedSprite2D.FlipH = false;
			}
		}

		// adding velocity to mob
		Velocity = direction * speed;
		MoveAndSlide();
	}

	public Vector2 getPosition(){
		return GlobalPosition;
	}
}
