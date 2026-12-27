using System;
using System.IO;
using System.Threading.Tasks;
using System.Collections.Generic;
using GLTFast;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.UI;
using UnityEngine.EventSystems;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.UI;

namespace Freela
{
    public sealed class FreelaBootstrap : MonoBehaviour
    {
        [Header("Runtime scene")]
        [SerializeField] private int treeCount = 34;
        [SerializeField] private int grassBladeCount = 4800;
        private Material groundMaterial;
        private Transform environmentRoot;
        private readonly Dictionary<string, GltfImport> importedModels = new Dictionary<string, GltfImport>();

        private static float HeightAt(float x, float z)
        {
            float hills = Mathf.Sin(x * 0.075f) * 1.15f + Mathf.Cos(z * 0.061f) * 0.85f;
            float detail = Mathf.Sin((x + z) * 0.21f) * 0.16f + Mathf.Cos((x - z) * 0.17f) * 0.12f;
            return hills + detail;
        }

        private async void Start()
        {
            Application.targetFrameRate = 60;
            QualitySettings.vSyncCount = 0;
            BuildLighting();
            BuildTerrain();
            BuildRoad();
            BuildGrass();
            BuildPlayer();
            BuildHud();
            environmentRoot = new GameObject("Imported_Rural_Environment").transform;
            await LoadRuralAssets();
        }

        private void BuildLighting()
        {
            RenderSettings.fog = true;
            RenderSettings.fogMode = FogMode.ExponentialSquared;
            RenderSettings.fogDensity = 0.0032f;
            RenderSettings.fogColor = new Color(0.56f, 0.62f, 0.58f);
            var lightObject = new GameObject("Late_Afternoon_Sun");
            var sun = lightObject.AddComponent<Light>();
            sun.type = LightType.Directional;
            sun.intensity = 1.15f;
            sun.shadows = LightShadows.Soft;
            sun.shadowStrength = 0.72f;
            sun.color = new Color(1f, 0.88f, 0.72f);
            lightObject.transform.rotation = Quaternion.Euler(42f, -32f, 0f);
            RenderSettings.sun = sun;
            var fill = new GameObject("Sky_Fill").AddComponent<Light>();
            fill.type = LightType.Directional;
            fill.intensity = 0.22f;
            fill.color = new Color(0.58f, 0.72f, 1f);
            fill.transform.rotation = Quaternion.Euler(18f, 145f, 0f);
        }

        private void BuildTerrain()
        {
            const int resolution = 160;
            const float size = 110f;
            var mesh = new Mesh { name = "Sculpted_Rural_Terrain" };
            mesh.indexFormat = IndexFormat.UInt32;
            var vertices = new Vector3[(resolution + 1) * (resolution + 1)];
            var uv = new Vector2[vertices.Length];
            var triangles = new int[resolution * resolution * 6];
            for (int z = 0; z <= resolution; z++)
            for (int x = 0; x <= resolution; x++)
            {
                int i = z * (resolution + 1) + x;
                float px = (float)x / resolution * size - size * 0.5f;
                float pz = (float)z / resolution * size - size * 0.5f;
                float hills = Mathf.Sin(px * 0.075f) * 1.15f + Mathf.Cos(pz * 0.061f) * 0.85f;
                float detail = Mathf.Sin((px + pz) * 0.21f) * 0.16f + Mathf.Cos((px - pz) * 0.17f) * 0.12f;
                vertices[i] = new Vector3(px, hills + detail, pz);
                uv[i] = new Vector2((float)x / resolution * 12f, (float)z / resolution * 12f);
                if (x < resolution && z < resolution)
                {
                    int t = (z * resolution + x) * 6;
                    triangles[t] = i; triangles[t + 1] = i + resolution + 1; triangles[t + 2] = i + 1;
                    triangles[t + 3] = i + 1; triangles[t + 4] = i + resolution + 1; triangles[t + 5] = i + resolution + 2;
                }
            }
            mesh.vertices = vertices; mesh.uv = uv; mesh.triangles = triangles; mesh.RecalculateNormals();
            var terrain = new GameObject("Rural_Terrain_PBR");
            terrain.transform.SetParent(transform, false);
            var filter = terrain.AddComponent<MeshFilter>(); filter.sharedMesh = mesh;
            var renderer = terrain.AddComponent<MeshRenderer>();
            groundMaterial = new Material(Shader.Find("Universal Render Pipeline/Lit"));
            groundMaterial.name = "Ground_PBR";
            groundMaterial.SetColor("_BaseColor", new Color(0.47f, 0.43f, 0.31f));
            groundMaterial.SetFloat("_Smoothness", 0.12f);
            var albedo = Resources.Load<Texture2D>("FreelaGround/albedo");
            var normal = Resources.Load<Texture2D>("FreelaGround/normal_gl");
            if (albedo != null) groundMaterial.SetTexture("_BaseMap", albedo);
            if (normal != null) { groundMaterial.SetTexture("_BumpMap", normal); groundMaterial.EnableKeyword("_NORMALMAP"); }
            renderer.sharedMaterial = groundMaterial;
            terrain.AddComponent<MeshCollider>().sharedMesh = mesh;
        }

        private void BuildRoad()
        {
            const int segments = 120;
            const float halfWidth = 3.2f;
            var vertices = new Vector3[(segments + 1) * 2];
            var uv = new Vector2[vertices.Length];
            var triangles = new int[segments * 6];
            for (int i = 0; i <= segments; i++)
            {
                float t = (float)i / segments;
                float z = -52f + t * 104f;
                float x = Mathf.Sin(z * 0.047f) * 7.5f + Mathf.Sin(z * 0.11f) * 1.4f;
                float y = HeightAt(x, z) + 0.08f;
                int v = i * 2;
                vertices[v] = new Vector3(x - halfWidth, y, z);
                vertices[v + 1] = new Vector3(x + halfWidth, y, z);
                uv[v] = new Vector2(0f, t * 18f);
                uv[v + 1] = new Vector2(1f, t * 18f);
                if (i < segments)
                {
                    int q = i * 6;
                    triangles[q] = v; triangles[q + 1] = v + 2; triangles[q + 2] = v + 1;
                    triangles[q + 3] = v + 1; triangles[q + 4] = v + 2; triangles[q + 5] = v + 3;
                }
            }
            var mesh = new Mesh { name = "Winding_Dirt_Road_Mesh" };
            mesh.vertices = vertices; mesh.uv = uv; mesh.triangles = triangles; mesh.RecalculateNormals();
            var road = new GameObject("Winding_Dirt_Track");
            road.transform.SetParent(transform, false);
            road.AddComponent<MeshFilter>().sharedMesh = mesh;
            var material = new Material(Shader.Find("Universal Render Pipeline/Lit"));
            material.color = new Color(0.35f, 0.28f, 0.19f);
            material.SetFloat("_Smoothness", 0.07f);
            road.AddComponent<MeshRenderer>().sharedMaterial = material;
            road.AddComponent<MeshCollider>().sharedMesh = mesh;
        }

        private void BuildGrass()
        {
            var mesh = new Mesh { name = "Instanced_Grass_Clumps" };
            int blades = Mathf.Clamp(grassBladeCount, 500, 12000);
            var vertices = new Vector3[blades * 4];
            var uv = new Vector2[vertices.Length];
            var triangles = new int[blades * 6];
            var random = new System.Random(713);
            for (int i = 0; i < blades; i++)
            {
                float x = (float)random.NextDouble() * 96f - 48f;
                float z = (float)random.NextDouble() * 96f - 48f;
                float roadCenter = Mathf.Sin(z * 0.047f) * 7.5f + Mathf.Sin(z * 0.11f) * 1.4f;
                if (Mathf.Abs(x - roadCenter) < 4.0f) x += x < roadCenter ? -5.5f : 5.5f;
                float y = HeightAt(x, z) + 0.025f;
                float w = 0.035f + (float)random.NextDouble() * 0.035f;
                float h = 0.18f + (float)random.NextDouble() * 0.30f;
                int v = i * 4;
                vertices[v] = new Vector3(x - w, y, z);
                vertices[v + 1] = new Vector3(x + w, y, z);
                vertices[v + 2] = new Vector3(x - w * 0.18f, y + h, z + 0.04f);
                vertices[v + 3] = new Vector3(x + w * 0.18f, y + h, z + 0.04f);
                uv[v] = new Vector2(0, 0); uv[v + 1] = new Vector2(1, 0); uv[v + 2] = new Vector2(0, 1); uv[v + 3] = new Vector2(1, 1);
                int t = i * 6;
                triangles[t] = v; triangles[t + 1] = v + 2; triangles[t + 2] = v + 1;
                triangles[t + 3] = v + 1; triangles[t + 4] = v + 2; triangles[t + 5] = v + 3;
            }
            mesh.vertices = vertices; mesh.uv = uv; mesh.triangles = triangles; mesh.RecalculateNormals();
            var grass = new GameObject("Natural_Grass_Cover");
            grass.transform.SetParent(transform, false);
            grass.AddComponent<MeshFilter>().sharedMesh = mesh;
            var material = new Material(Shader.Find("Universal Render Pipeline/Lit"));
            material.color = new Color(0.26f, 0.34f, 0.16f);
            material.SetFloat("_Smoothness", 0.05f);
            grass.AddComponent<MeshRenderer>().sharedMaterial = material;
        }

        private void BuildPlayer()
        {
            var player = new GameObject("Player_FPS");
            player.transform.position = new Vector3(-7f, HeightAt(-7f, -18f) + 0.12f, -18f);
            var controller = player.AddComponent<CharacterController>();
            controller.height = 1.8f; controller.radius = 0.34f; controller.center = new Vector3(0f, 0.9f, 0f);
            var cameraObject = new GameObject("FirstPersonCamera");
            cameraObject.transform.SetParent(player.transform, false);
            cameraObject.transform.localPosition = new Vector3(0f, 1.58f, 0f);
            var camera = cameraObject.AddComponent<Camera>();
            camera.fieldOfView = 78f;
            camera.nearClipPlane = 0.04f;
            cameraObject.AddComponent<AudioListener>();
            player.AddComponent<FpsPlayerController>().Initialize(controller, cameraObject.transform);
            _ = LoadModel("FreelaAssets/Weapons/first_person_rifle.glb", cameraObject.transform, new Vector3(0.28f, -0.26f, 0.48f), new Vector3(0.72f, 0.72f, 0.72f), new Vector3(0f, 180f, 0f));
        }

        private void BuildHud()
        {
            var canvasObject = new GameObject("Mobile_HUD", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            var canvas = canvasObject.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            var scaler = canvasObject.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1920, 1080);
            scaler.matchWidthOrHeight = 0.5f;
            if (FindObjectOfType<EventSystem>() == null) new GameObject("EventSystem", typeof(EventSystem), typeof(InputSystemUIInputModule));
            CreateText(canvas.transform, "FREELA FPS  |  TREINO", 26, new Vector2(0.02f, 0.95f), new Vector2(0.35f, 0.99f), TextAnchor.MiddleLeft);
            FpsPlayerController.HudText = CreateText(canvas.transform, "VIDA  100     MUNIÇÃO  30 / 120", 24, new Vector2(0.34f, 0.02f), new Vector2(0.68f, 0.08f), TextAnchor.MiddleCenter);
            CreatePanel(canvas.transform, "Move_Joystick", new Vector2(0.03f, 0.08f), new Vector2(0.23f, 0.38f), new Color(1, 1, 1, 0.12f)).AddComponent<VirtualJoystick>();
            var look = CreatePanel(canvas.transform, "Look_Area", new Vector2(0.52f, 0.12f), new Vector2(0.97f, 0.90f), new Color(1, 1, 1, 0.015f));
            look.AddComponent<LookPad>();
            CreateHoldButton(canvas.transform, "DISPARAR", new Vector2(0.83f, 0.08f), new Vector2(0.96f, 0.25f), true, false);
            CreateHoldButton(canvas.transform, "MIRAR", new Vector2(0.70f, 0.08f), new Vector2(0.81f, 0.20f), false, true);
            CreateButton(canvas.transform, "PULAR", new Vector2(0.58f, 0.08f), new Vector2(0.68f, 0.20f), () => FpsPlayerController.JumpRequested = true);
            CreateButton(canvas.transform, "RECARREGAR", new Vector2(0.84f, 0.29f), new Vector2(0.96f, 0.39f), () => FpsPlayerController.ReloadRequested = true);
        }

        private GameObject CreatePanel(Transform parent, string name, Vector2 min, Vector2 max, Color color)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image));
            go.transform.SetParent(parent, false);
            var rect = go.GetComponent<RectTransform>(); rect.anchorMin = min; rect.anchorMax = max; rect.offsetMin = Vector2.zero; rect.offsetMax = Vector2.zero;
            go.GetComponent<Image>().color = color;
            return go;
        }

        private Text CreateText(Transform parent, string value, int size, Vector2 min, Vector2 max, TextAnchor anchor)
        {
            var go = new GameObject("HUD_" + value, typeof(RectTransform), typeof(Text));
            go.transform.SetParent(parent, false);
            var rect = go.GetComponent<RectTransform>(); rect.anchorMin = min; rect.anchorMax = max; rect.offsetMin = Vector2.zero; rect.offsetMax = Vector2.zero;
            var text = go.GetComponent<Text>(); text.text = value; text.font = Resources.GetBuiltinResource<Font>("Arial.ttf"); text.fontSize = size; text.color = Color.white; text.alignment = anchor; text.fontStyle = FontStyle.Bold;
            return text;
        }

        private void CreateButton(Transform parent, string label, Vector2 min, Vector2 max, Action action)
        {
            var go = CreatePanel(parent, "Button_" + label, min, max, new Color(0.10f, 0.14f, 0.12f, 0.76f));
            var button = go.AddComponent<Button>(); button.onClick.AddListener(() => action());
            var textGo = new GameObject("Label", typeof(RectTransform), typeof(Text)); textGo.transform.SetParent(go.transform, false);
            var rect = textGo.GetComponent<RectTransform>(); rect.anchorMin = Vector2.zero; rect.anchorMax = Vector2.one; rect.offsetMin = Vector2.zero; rect.offsetMax = Vector2.zero;
            var text = textGo.GetComponent<Text>(); text.text = label; text.font = Resources.GetBuiltinResource<Font>("Arial.ttf"); text.fontSize = 18; text.color = Color.white; text.alignment = TextAnchor.MiddleCenter; text.fontStyle = FontStyle.Bold;
        }

        private void CreateHoldButton(Transform parent, string label, Vector2 min, Vector2 max, bool fire, bool aim)
        {
            var go = CreatePanel(parent, "Hold_" + label, min, max, new Color(0.45f, 0.13f, 0.08f, 0.72f));
            var hold = go.AddComponent<HoldActionButton>(); hold.fire = fire; hold.aim = aim; hold.aim = aim;
            var textGo = new GameObject("Label", typeof(RectTransform), typeof(Text)); textGo.transform.SetParent(go.transform, false);
            var rect = textGo.GetComponent<RectTransform>(); rect.anchorMin = Vector2.zero; rect.anchorMax = Vector2.one; rect.offsetMin = Vector2.zero; rect.offsetMax = Vector2.zero;
            var text = textGo.GetComponent<Text>(); text.text = label; text.font = Resources.GetBuiltinResource<Font>("Arial.ttf"); text.fontSize = 18; text.color = Color.white; text.alignment = TextAnchor.MiddleCenter; text.fontStyle = FontStyle.Bold;
        }

        private async Task LoadRuralAssets()
        {
            await LoadModel("FreelaAssets/Structures/red_wooden_barn.glb", environmentRoot, new Vector3(13f, HeightAt(13f, 16f), 16f), Vector3.one * 2.2f, Vector3.zero);
            string[] trees = { "FreelaAssets/Nature/pine_tree.glb", "FreelaAssets/Nature/aspen_tree.glb", "FreelaAssets/Nature/fir_tree.glb" };
            var random = new System.Random(911);
            for (int i = 0; i < treeCount; i++)
            {
                float x = (float)random.NextDouble() * 88f - 44f;
                float z = (float)random.NextDouble() * 88f - 44f;
                if (Mathf.Abs(x) < 8f && z > -28f && z < 18f) continue;
                float y = HeightAt(x, z);
                string path = trees[i % trees.Length];
                await LoadModel(path, environmentRoot, new Vector3(x, y, z), Vector3.one * UnityEngine.Random.Range(0.78f, 1.2f), new Vector3(0f, UnityEngine.Random.Range(0f, 360f), 0f));
            }
            await LoadModel("FreelaAssets/Characters/civilian_01.glb", environmentRoot, new Vector3(5f, HeightAt(5f, -4f), -4f), Vector3.one, new Vector3(0f, 150f, 0f));
            await LoadModel("FreelaAssets/Characters/civilian_02.glb", environmentRoot, new Vector3(-7f, HeightAt(-7f, 8f), 8f), Vector3.one, new Vector3(0f, -40f, 0f));
            await LoadModel("FreelaAssets/Structures/open_hay_barn.glb", environmentRoot, new Vector3(-18f, HeightAt(-18f, 22f), 22f), Vector3.one * 1.8f, new Vector3(0f, 18f, 0f));
            for (int i = 0; i < 12; i++)
            {
                float x = UnityEngine.Random.Range(-42f, 42f);
                float z = UnityEngine.Random.Range(-42f, 42f);
                if (Mathf.Abs(x) < 7f && z > -30f && z < 22f) continue;
                float y = Mathf.Sin(x * 0.075f) * 1.15f + Mathf.Cos(z * 0.061f) * 0.85f;
                await LoadModel("FreelaAssets/Nature/blueberry_bush.glb", environmentRoot, new Vector3(x, y, z), Vector3.one * UnityEngine.Random.Range(0.65f, 1.15f), new Vector3(0f, UnityEngine.Random.Range(0f, 360f), 0f));
            }
        }

        private async Task LoadModel(string relativePath, Transform parent, Vector3 position, Vector3 scale, Vector3 rotation)
        {
            string path = Path.Combine(Application.streamingAssetsPath, relativePath).Replace('\\\\', '/');
#if UNITY_EDITOR || UNITY_STANDALONE
            path = new Uri(Path.GetFullPath(path)).AbsoluteUri;
#endif
            if (!importedModels.TryGetValue(relativePath, out GltfImport gltf))
            {
                gltf = new GltfImport();
                // GLTFast resolves StreamingAssets URLs through UnityWebRequest, including Android APK and WebGL.
                bool loaded = await gltf.Load(path);
                if (!loaded) { Debug.LogWarning("GLB import failed: " + relativePath); return; }
                importedModels.Add(relativePath, gltf);
            }
            var instance = new GameObject(Path.GetFileNameWithoutExtension(relativePath));
            instance.transform.SetParent(parent, false);
            instance.transform.localPosition = position;
            instance.transform.localScale = scale;
            instance.transform.localRotation = Quaternion.Euler(rotation);
            bool instantiated = await gltf.InstantiateMainSceneAsync(instance.transform);
            if (!instantiated) Debug.LogWarning("GLB scene instantiation failed: " + relativePath);
        }
    }

    public sealed class FpsPlayerController : MonoBehaviour
    {
        public static bool JumpRequested;
        public static bool ReloadRequested;
        public static bool FireHeld;
        public static bool AimHeld;
        public static Text HudText;
        private int magazine = 30;
        private int reserveAmmo = 120;
        private CharacterController body;
        private Transform view;
        private float pitch;
        private float verticalVelocity;
        private float fireCooldown;
        public void Initialize(CharacterController characterController, Transform cameraTransform) { body = characterController; view = cameraTransform; }

        private void Update()
        {
            if (body == null || view == null) return;
            float dt = Time.deltaTime;
            Vector2 move = VirtualJoystick.Value;
            if (move.sqrMagnitude < 0.001f && Keyboard.current != null)
            {
                float x = (Keyboard.current.dKey.isPressed ? 1f : 0f) - (Keyboard.current.aKey.isPressed ? 1f : 0f);
                float y = (Keyboard.current.wKey.isPressed ? 1f : 0f) - (Keyboard.current.sKey.isPressed ? 1f : 0f);
                move = new Vector2(x, y).normalized;
            }
            Vector2 look = LookPad.ConsumeDelta();
            if (look.sqrMagnitude < 0.001f && Mouse.current != null && Mouse.current.rightButton.isPressed)
                look = Mouse.current.delta.ReadValue() * 0.12f;
            transform.Rotate(Vector3.up, look.x * 0.12f, Space.World);
            var playerCamera = view.GetComponent<Camera>();
            if (playerCamera != null) playerCamera.fieldOfView = Mathf.Lerp(playerCamera.fieldOfView, AimHeld ? 54f : 78f, dt * 13f);
            pitch = Mathf.Clamp(pitch - look.y * 0.12f, -82f, 82f);
            view.localRotation = Quaternion.Euler(pitch, 0f, 0f);
            Vector3 direction = transform.right * move.x + transform.forward * move.y;
            if (direction.sqrMagnitude > 1f) direction.Normalize();
            float speed = (Keyboard.current != null && Keyboard.current.leftShiftKey.isPressed) ? 7.2f : 4.8f;
            if (body.isGrounded) verticalVelocity = -1.2f;
            else verticalVelocity -= 19f * dt;
            if (JumpRequested && body.isGrounded) verticalVelocity = 6.2f;
            JumpRequested = false;
            Vector3 velocity = direction * speed; velocity.y = verticalVelocity;
            body.Move(velocity * dt);
            fireCooldown -= dt;
            if ((FireHeld || (Mouse.current != null && Mouse.current.leftButton.isPressed)) && fireCooldown <= 0f && magazine > 0)
            {
                fireCooldown = 0.12f;
                magazine--;
                if (Physics.Raycast(view.position, view.forward, out RaycastHit hit, 80f))
                    Debug.Log("Shot hit: " + hit.collider.name);
                UpdateAmmoHud();
            }
            if (ReloadRequested)
            {
                int needed = 30 - magazine;
                int loaded = Mathf.Min(needed, reserveAmmo);
                magazine += loaded;
                reserveAmmo -= loaded;
                ReloadRequested = false;
                UpdateAmmoHud();
            }
        }

        private void UpdateAmmoHud()
        {
            if (HudText != null) HudText.text = "VIDA  100     MUNIÇÃO  " + magazine + " / " + reserveAmmo;
        }
    }

    public sealed class VirtualJoystick : MonoBehaviour, IPointerDownHandler, IDragHandler, IPointerUpHandler
    {
        public static Vector2 Value;
        private RectTransform rect;
        private Vector2 origin;
        private void Awake() { rect = GetComponent<RectTransform>(); }
        public void OnPointerDown(PointerEventData eventData) { origin = eventData.position; OnDrag(eventData); }
        public void OnDrag(PointerEventData eventData)
        {
            Vector2 delta = eventData.position - origin;
            Value = Vector2.ClampMagnitude(delta / Mathf.Max(80f, rect.rect.width * 0.32f), 1f);
        }
        public void OnPointerUp(PointerEventData eventData) { Value = Vector2.zero; }
    }

    public sealed class LookPad : MonoBehaviour, IPointerDownHandler, IDragHandler
    {
        private static Vector2 delta;
        private Vector2 previous;
        public void OnPointerDown(PointerEventData eventData) { previous = eventData.position; }
        public void OnDrag(PointerEventData eventData) { delta += eventData.position - previous; previous = eventData.position; }
        public static Vector2 ConsumeDelta() { Vector2 result = delta; delta = Vector2.zero; return result; }
    }

    public sealed class HoldActionButton : MonoBehaviour, IPointerDownHandler, IPointerUpHandler
    {
        public bool fire;
        public bool aim;
        public void OnPointerDown(PointerEventData eventData)
        {
            if (fire) FpsPlayerController.FireHeld = true;
            if (aim) FpsPlayerController.AimHeld = true;
        }
        public void OnPointerUp(PointerEventData eventData)
        {
            if (fire) FpsPlayerController.FireHeld = false;
            if (aim) FpsPlayerController.AimHeld = false;
        }
    }
}
