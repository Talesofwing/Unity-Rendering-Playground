using UnityEngine;

public class Rotator : MonoBehaviour
{
    [SerializeField]
    private AroundMode _aroundMode;

    [SerializeField, DisplayProperty("_aroundMode", (int)AroundMode.Target)]
    private Transform _target;

    [SerializeField, DisplayProperty("_aroundMode", (int)AroundMode.Position)]
    private Vector3 _point;

    [SerializeField]
    private float _speed = 15;

    private void Update()
    {
        switch (_aroundMode)
        {
            case AroundMode.Target:
                RotateAroundTarget();

                break;
            case AroundMode.Position:
                RotateAroundPosition();

                break;
            case AroundMode.Self:
                RotateAroundSelf();

                break;
        }
    }

    private void RotateAroundTarget()
    {
        transform.RotateAround(_target.position, Vector3.up, _speed * Time.deltaTime);
    }

    private void RotateAroundPosition()
    {
        transform.RotateAround(_point, Vector3.up, _speed * Time.deltaTime);
    }

    private void RotateAroundSelf()
    {
        transform.Rotate(Vector3.up, _speed * Time.deltaTime);
    }

    public enum AroundMode
    {
        Target,
        Position,
        Self,
    }
}
