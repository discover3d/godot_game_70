using Godot;
using System;
using System.Linq;
// catw
public partial class Player2 : Node2D
{
	const float speed = 30f;
	const float speedUpDuration = 3f;
	// Called when the node enters the scene tree for the first time.
	
	private CharacterBody2D _characterBody2D;

	private AnimatedSprite2D _myAnimatedSprite2D;
	private Timer _timer;

	private Godot.Vector2 currentVelocity;
	private float speedUp = 1;

	public override void _Ready()
	{
		//PrintTreePretty();

		// attaching nodes to script
		_characterBody2D = GetNode<CharacterBody2D>("CharacterBody2D");
		_myAnimatedSprite2D = _characterBody2D.GetNode<AnimatedSprite2D>("AnimatedSprite2D");
		_timer = _characterBody2D.GetNode<Timer>("Timer");
		_timer.Timeout += OnTimerTimeout;


		
	}

	// Called every frame. 'delta' is the elapsed time since the previous frame.
	public override void _Process(double delta)
	{
		// movement
		base._PhysicsProcess(delta);
		handleInput();
		_characterBody2D.Velocity = currentVelocity;
		_characterBody2D.MoveAndSlide();

		detectNearestEnemy();
	}

	public void handleInput(){
		currentVelocity = Input.GetVector("walk_left", "walk_right", "walk_up", "walk_down");

		// flip horizontal animation for walking left and right
		if(Input.IsActionPressed("walk_left")){
			if(!_myAnimatedSprite2D.FlipH){
				_myAnimatedSprite2D.FlipH = true;
			}
		}
		if(Input.IsActionPressed("walk_right")){
			if(_myAnimatedSprite2D.FlipH){
				_myAnimatedSprite2D.FlipH = false;
			}
		}

		// space to gain speed buff
		if(Input.IsActionPressed("speedUp")){
			speedUp = 5;
			if(_timer.IsStopped()){
				_timer.Start(speedUpDuration);
				
			}
			
		}
		// play different animations if player is moving/standing still
		if(currentVelocity.Length() == 0){
			_myAnimatedSprite2D.Play("idle");
		}
		else {
			_myAnimatedSprite2D.Play("run");
		}

		// finally give the player velocity
		currentVelocity *= speed*speedUp;
		
	}


	
	private void OnTimerTimeout(){
		// buff expires, reset speed to natural
		speedUp = 1;
	}

	private void detectNearestEnemy(){
		var enemyList = GetTree().GetNodesInGroup("enemy").Cast<Mob>().ToArray();
		Mob lowestDistanceEnemy = enemyList[0];
		for (var i = 0; i < enemyList.Length; i++)
		{
			var temp = GlobalPosition.DistanceSquaredTo(enemyList[i].GlobalPosition);
			if(GlobalPosition.DistanceSquaredTo(lowestDistanceEnemy.GlobalPosition) > temp){
				lowestDistanceEnemy = enemyList[i];
			}
		}
		// do something to nearest enemy ?
		//GD.Print(lowestDistanceEnemy);
	}
}
