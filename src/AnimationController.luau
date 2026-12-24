
local AnimationController = {}
AnimationController.__index = AnimationController

function AnimationController.new(animator)
    assert(animator and animator:IsA("Animator"),
        "A valid Animator is required")

    local self = setmetatable({}, AnimationController)

    self.Animator = animator
    self.Tracks = {}
    self.CurrentTrack = nil

    return self
end

function AnimationController:Load(name, animationId, priority)
    assert(not self.Tracks[name], "Animation already loaded")

    local animation = Instance.new("Animation")
    animation.AnimationId = "rbxassetid://" .. tostring(animationId)

    local track = self.Animator:LoadAnimation(animation)
    animation:Destroy()

    track.Priority = priority or Enum.AnimationPriority.Action

    self.Tracks[name] = track

    return track
end

function AnimationController:Play(name, fadeTime, speed)
    local track = self.Tracks[name]
    assert(track, "Animation not found: " .. name)

    fadeTime = fadeTime or 0.15
    speed = speed or 1

    if self.CurrentTrack == track and track.IsPlaying then
        track:AdjustSpeed(speed)
        return track
    end

    if self.CurrentTrack then
        self.CurrentTrack:Stop(fadeTime)
    end

    track:Play(fadeTime, 1, speed)
    self.CurrentTrack = track

    return track
end

function AnimationController:Stop(fadeTime)
    if self.CurrentTrack then
        self.CurrentTrack:Stop(fadeTime or 0.15)
        self.CurrentTrack = nil
    end
end

function AnimationController:SetSpeed(speed)
    if self.CurrentTrack then
        self.CurrentTrack:AdjustSpeed(speed)
    end
end

function AnimationController:Destroy()
    for _, track in pairs(self.Tracks) do
        track:Stop(0)
        track:Destroy()
    end

    table.clear(self.Tracks)
    self.CurrentTrack = nil
end

function AnimationController:OnMarker(name, markerName, callback)
    local track = self.Tracks[name]

    assert(track, "Animation not found: " .. name)
    assert(type(callback) == "function", "Invalid callback")

    return track:GetMarkerReachedSignal(markerName):Connect(callback)
end

function AnimationController:SetLooped(name, enabled)
    local track = self.Tracks[name]

    assert(track, "Animation not found: " .. name)

    track.Looped = enabled
end

function AnimationController:IsPlaying(name)
    local track = self.Tracks[name]

    return track ~= nil and track.IsPlaying
end

function AnimationController:GetTrack(name)
    return self.Tracks[name]
end


return AnimationController
