import { createActor } from "@/backend";
import { useActor } from "@caffeineai/core-infrastructure";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

export function useUniverse() {
  const { actor, isFetching } = useActor(createActor);
  return useQuery({
    queryKey: ["universe"],
    queryFn: async () => {
      if (!actor) return null;
      return actor.getUniverse();
    },
    enabled: !!actor && !isFetching,
  });
}

export function useArc() {
  const { actor, isFetching } = useActor(createActor);
  return useQuery({
    queryKey: ["arc"],
    queryFn: async () => {
      if (!actor) return null;
      return actor.getArc();
    },
    enabled: !!actor && !isFetching,
  });
}

export function useEpisodes() {
  const { actor, isFetching } = useActor(createActor);
  return useQuery({
    queryKey: ["episodes"],
    queryFn: async () => {
      if (!actor) return [];
      return actor.listEpisodes();
    },
    enabled: !!actor && !isFetching,
  });
}

export function useEpisodeCount() {
  const { actor, isFetching } = useActor(createActor);
  return useQuery({
    queryKey: ["episodeCount"],
    queryFn: async () => {
      if (!actor) return 0n;
      return actor.getEpisodeCount();
    },
    enabled: !!actor && !isFetching,
  });
}

export function useEpisodeStatusCounts() {
  const { actor, isFetching } = useActor(createActor);
  return useQuery({
    queryKey: ["episodeStatusCounts"],
    queryFn: async () => {
      if (!actor) return [];
      return actor.getEpisodeStatusCounts();
    },
    enabled: !!actor && !isFetching,
  });
}

export function useGenerateUniverse() {
  const { actor } = useActor(createActor);
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: async (seed: string) => {
      if (!actor) throw new Error("Backend is not ready");
      return actor.generateUniverse(seed);
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: ["universe"] });
    },
  });
}

export function useGenerateArc() {
  const { actor } = useActor(createActor);
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: async () => {
      if (!actor) throw new Error("Backend is not ready");
      return actor.generateArc();
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: ["arc"] });
    },
  });
}

export function useGenerateEpisode() {
  const { actor } = useActor(createActor);
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: async () => {
      if (!actor) throw new Error("Backend is not ready");
      return actor.generateEpisode();
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: ["episodes"] });
      void queryClient.invalidateQueries({ queryKey: ["episodeCount"] });
      void queryClient.invalidateQueries({ queryKey: ["episodeStatusCounts"] });
    },
  });
}
