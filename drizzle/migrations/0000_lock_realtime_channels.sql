CREATE POLICY "Admins can receive live screens and alerts"
ON realtime.messages FOR SELECT TO authenticated
USING (
  (realtime.topic() LIKE 'live-screenshots-%' OR realtime.topic() = 'admin-alerts')
  AND public.has_role(auth.uid(), 'admin')
);

CREATE POLICY "Competitors can send to their own room"
ON realtime.messages FOR INSERT TO authenticated
WITH CHECK (
  realtime.topic() LIKE 'live-screenshots-%'
  AND (
    public.has_role(auth.uid(), 'admin')
    OR EXISTS (
      SELECT 1 FROM public.competitors c
      WHERE c.user_id = auth.uid()
        AND c.status = 'online'
        AND realtime.topic() = 'live-screenshots-' || c.room
    )
  )
);