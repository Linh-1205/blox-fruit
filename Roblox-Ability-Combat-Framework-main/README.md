📖 **Roblox-Ability-Combat-Framework**

This is an open-source project for anyone to modify and use.  😊

😆 **How to use it?**

**Installation & SetupTo get the framework running, move the files from this repository into your Roblox Studio Explorer following this specific order:**

**1. The Shared Modules (ReplicatedStorage)**
First, create a folder in ReplicatedStorage named Modules. Inside that, create a folder named Abilities.HitboxSystem.lua, DamagePipeline.lua, and CooldownManager.lua $\rightarrow$ Place these directly in the Modules folder.Slash.lua $\rightarrow$ Place this inside the Abilities folder.Why? These are the "Shared" logic. Both the server and the client need to see these to understand how the combat math works.

**2. The Brain (ServerScriptService)**
ArchitectCombat.lua: Place this in ServerScriptService.Connection: This script is the "Master." When it starts, it automatically looks for the modules in ReplicatedStorage and creates the CombatRemote if it doesn't exist yet.

**3. The Input (StarterPlayerScripts)**
CombatClient.lua: Place this in StarterPlayer -> StarterPlayerScripts.Connection: This script listens for your keyboard (like the 'F' key). When you press it, it sends a "request" to the ArchitectCombat script on the server.

4. The "CombatTarget" Tag (Crucial!)
Because CollectionService is used for performance, the system will only hit things that have the right tag. Open the Tag Editor in Roblox Studio. Create a tag named CombatTarget. Apply this tag to any NPC or Player Character you want to be able to damage.

**How they connect** 
1. Client (The Flow)Client (CombatClient) detects a key press -> Fires a RemoteEvent.Server
2. Server (ArchitectCombat) receives the event -> Asks CooldownManager if the player is allowed to attack yet.
3. Server asks HitboxSystem to find targets with the CombatTarget tag.
4. Server sends those targets to DamagePipeline to actually reduce their health.
5. Server tells all Clients to play the animation/VFX.

🌈 **How does it works?**

⌨️ **1. Client/Server Separation**

The provided structure enforces Server Authority. The client is restricted to sending "Intent" (e.g., RemoteEvent:FireServer("AbilityName")). The server validates:

Cooldowns: Using os.clock() prevents local clock manipulation.

Proximity: Verifies the attacker is physically capable of hitting the target.

State: Ensures the player isn't stunned, dead, or exploiting.

⌨️ **2. The Damage Pipeline**

Never call :TakeDamage() directly from a tool script. All damage must pass through a DamageProcessor. This allows for a centralized "Global Modifier" check (e.g., armor calculations, elemental resistances, or logging) in one location rather than scattered across 50 ability scripts.

⌨️ **3. Spatial Hitbox vs. Touched**

GetPartBoundsInBox (Spatial Query) is used instead of .Touched. .Touched is physically simulated, unreliable at high velocities, and easily exploited. Spatial queries allow for frame-perfect frame-data alignment with animations.

⌨️ **4. Memory Management & Performance**

Luau Type Checking: --!strict ensures that type mismatches are caught during development, not at runtime.

Task Library: All delays must use task.wait() to utilize the Task Scheduler's efficiency over the legacy wait().

Instance.new(): Per my core rules, the Parent property is never set in the second argument to avoid unnecessary physics/rendering calculations during property assignment.

⌨️ **5. CollectionService**

For a production GitHub repo, use CollectionService tags (e.g., "Hittable") to filter OverlapParams. This prevents the hitbox from checking every stone and leaf in the workspace, significantly reducing CPU overhead during high-frequency combat.

This system is modular, and uses !strict mode; meaning it verifies that a reference is valid, and that the syntax is clear. Generally speaking, a full combat system requires local side validation for calculations and player input, which then connects using events or attributes, to a server script. The server script connects to modules, or vice-versa connecting to the local side for information, or client side manipulation. 

**Server-side is responsible for client validation, for security reasons. It doesnt trust the client, it only gathers data for execution.**


**Pro Tip: How to use with Rojo? (VS code)** 📗
If you are using Rojo to manage your project, you can map these files directly in your default.project.json. Make sure to test the scripts, and adjust if needed.


**JSON CODE (To be inserted within the JSON script for studio reference for scripts, and modules)**

```json
"ReplicatedStorage": {
  "Modules": {
    "$path": "src/shared/modules"
  }
},
"ServerScriptService": {
  "CombatServer": {
    "$path": "src/server/ArchitectCombat.lua"
  }
}
```
